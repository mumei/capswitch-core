import Foundation
import OSLog

final class CapsLockRemapper {
  typealias Mapping = [String: UInt64]

  static let sourceKey = "HIDKeyboardModifierMappingSrc"
  static let destinationKey = "HIDKeyboardModifierMappingDst"
  static let capsLockUsage: UInt64 = 0x7_0000_0039
  static let f18Usage: UInt64 = 0x7_0000_006D
  private static let backupDefaultsKey =
    "Capswitch.CapsLockRemapper.OriginalCapsMappings.v1"
  private static let logger = Logger(
    subsystem: "app.capswitch.Capswitch",
    category: "CapsLockRemapper"
  )

  private let defaults: UserDefaults
  private var originalCapsMappings: [Mapping]?

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  var isApplied: Bool {
    originalCapsMappings != nil
  }

  func apply() throws {
    guard originalCapsMappings == nil else { return }
    let current = try readMappings()
    let persistedBackup = try readPersistedBackup()
    let backup =
      persistedBackup
      ?? Self.originalCapsLockMappings(in: current)

    if persistedBackup == nil {
      try persistBackup(backup)
    }
    originalCapsMappings = backup

    do {
      let target = Self.replacingCapsLockMapping(in: current)
      try setMappings(target)
      try verifyCapsLockMappings(
        Self.capsLockMappings(in: target)
      )
    } catch {
      // The mapping may already have been applied even when verification
      // fails. Keep both backups so stop() can still restore Caps Lock.
      throw error
    }
  }

  @discardableResult
  func restore() -> Bool {
    do {
      let current = try readMappings()
      let persistedBackup = try readPersistedBackup()
      let backup = originalCapsMappings ?? persistedBackup
      let hasCapswitchMapping = Self.capsLockMappings(in: current)
        .contains {
          $0[Self.destinationKey] == Self.f18Usage
        }

      // An older process can leave Caps Lock -> F18 behind without a
      // persistent backup. Treat that exact mapping as Capswitch-owned and
      // remove only it, while preserving every unrelated HID mapping.
      guard backup != nil || hasCapswitchMapping else {
        return true
      }

      let original = backup ?? []
      let target = Self.restoringCapsLockMappings(
        in: current,
        originalCapsLockMappings: original
      )
      try setMappings(target)
      try verifyCapsLockMappings(original)
      originalCapsMappings = nil
      clearPersistedBackup()
      Self.logger.info("Caps Lock mapping restored")
      return true
    } catch {
      // Keep the in-memory and persistent backup so a later stop attempt can
      // retry the restoration instead of accepting a disabled Caps Lock key.
      Self.logger.error(
        "Failed to restore Caps Lock mapping: \(error.localizedDescription, privacy: .public)"
      )
      return false
    }
  }

  static func replacingCapsLockMapping(in mappings: [Mapping]) -> [Mapping] {
    var result = mappings.filter {
      $0[sourceKey] != capsLockUsage
    }
    result.append([
      sourceKey: capsLockUsage,
      destinationKey: f18Usage,
    ])
    return result
  }

  static func restoringCapsLockMappings(
    in mappings: [Mapping],
    originalCapsLockMappings: [Mapping]
  ) -> [Mapping] {
    mappings.filter {
      $0[sourceKey] != capsLockUsage
    } + originalCapsLockMappings
  }

  static func capsLockMappings(in mappings: [Mapping]) -> [Mapping] {
    mappings.filter {
      $0[sourceKey] == capsLockUsage
    }
  }

  static func originalCapsLockMappings(in mappings: [Mapping]) -> [Mapping] {
    capsLockMappings(in: mappings).filter {
      // This exact mapping is the marker used by Capswitch. If it is already
      // present before a backup exists, it is residue from an older process,
      // not a safe original state to restore later.
      $0[destinationKey] != f18Usage
    }
  }

  static func parseMappings(_ output: String) throws -> [Mapping] {
    let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, trimmed != "(null)" else {
      return []
    }

    let data = Data(trimmed.utf8)
    var format = PropertyListSerialization.PropertyListFormat.openStep
    let propertyList = try PropertyListSerialization.propertyList(
      from: data,
      options: [],
      format: &format
    )
    guard let dictionaries = propertyList as? [[String: Any]] else {
      throw CapswitchError.inputMonitorUnavailable
    }
    return try dictionaries.map { dictionary in
      var mapping: Mapping = [:]
      for (key, value) in dictionary {
        if let number = value as? NSNumber {
          mapping[key] = number.uint64Value
        } else if let text = value as? String,
          let number = UInt64(text)
        {
          mapping[key] = number
        } else {
          throw CapswitchError.inputMonitorUnavailable
        }
      }
      return mapping
    }
  }

  private func readMappings() throws -> [Mapping] {
    let output = try runHIDUtil(arguments: [
      "property", "--get", "UserKeyMapping",
    ])
    do {
      return try Self.parseMappings(output)
    } catch {
      Self.logger.error(
        "Failed to parse hidutil output: \(error.localizedDescription, privacy: .public); output=\(output, privacy: .public)"
      )
      throw error
    }
  }

  private func setMappings(_ mappings: [Mapping]) throws {
    let payload = try JSONSerialization.data(
      withJSONObject: ["UserKeyMapping": mappings],
      options: [.sortedKeys]
    )
    guard let json = String(data: payload, encoding: .utf8) else {
      throw CapswitchError.inputMonitorUnavailable
    }
    _ = try runHIDUtil(arguments: [
      "property", "--set", json,
    ])
  }

  private func verifyCapsLockMappings(_ expected: [Mapping]) throws {
    let actual = Self.capsLockMappings(in: try readMappings())
    guard Self.normalized(actual) == Self.normalized(expected) else {
      Self.logger.error(
        "Caps Lock mapping verification failed expected=\(String(describing: expected), privacy: .public) actual=\(String(describing: actual), privacy: .public)"
      )
      throw CapswitchError.inputMonitorUnavailable
    }
  }

  private static func normalized(_ mappings: [Mapping]) -> [Mapping] {
    mappings.sorted {
      ($0[destinationKey] ?? 0) < ($1[destinationKey] ?? 0)
    }
  }

  private func persistBackup(_ mappings: [Mapping]) throws {
    let data = try JSONSerialization.data(
      withJSONObject: mappings,
      options: [.sortedKeys]
    )
    defaults.set(data, forKey: Self.backupDefaultsKey)
  }

  private func readPersistedBackup() throws -> [Mapping]? {
    guard let data = defaults.data(forKey: Self.backupDefaultsKey) else {
      return nil
    }
    let value = try JSONSerialization.jsonObject(with: data)
    guard let dictionaries = value as? [[String: Any]] else {
      throw CapswitchError.inputMonitorUnavailable
    }
    return try dictionaries.map { dictionary in
      var mapping: Mapping = [:]
      for (key, value) in dictionary {
        guard let number = value as? NSNumber else {
          throw CapswitchError.inputMonitorUnavailable
        }
        mapping[key] = number.uint64Value
      }
      return mapping
    }
  }

  private func clearPersistedBackup() {
    defaults.removeObject(forKey: Self.backupDefaultsKey)
  }

  private func runHIDUtil(arguments: [String]) throws -> String {
    let process = Process()
    let output = Pipe()
    let errors = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/hidutil")
    process.arguments = arguments
    process.standardOutput = output
    process.standardError = errors
    do {
      try process.run()
    } catch {
      Self.logger.error(
        "Failed to launch hidutil: \(error.localizedDescription, privacy: .public)"
      )
      throw error
    }
    process.waitUntilExit()
    let outputData = output.fileHandleForReading.readDataToEndOfFile()
    let errorData = errors.fileHandleForReading.readDataToEndOfFile()
    let outputText = String(decoding: outputData, as: UTF8.self)
    let errorText = String(decoding: errorData, as: UTF8.self)
    guard process.terminationStatus == 0 else {
      Self.logger.error(
        "hidutil failed status=\(process.terminationStatus) arguments=\(arguments.joined(separator: " "), privacy: .public) stderr=\(errorText, privacy: .public)"
      )
      throw CapswitchError.inputMonitorUnavailable
    }
    return outputText
  }
}
