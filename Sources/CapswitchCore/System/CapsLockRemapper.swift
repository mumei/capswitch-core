import Foundation
import OSLog

final class CapsLockRemapper {
  typealias Mapping = [String: UInt64]

  static let sourceKey = "HIDKeyboardModifierMappingSrc"
  static let destinationKey = "HIDKeyboardModifierMappingDst"
  static let capsLockUsage: UInt64 = 0x7_0000_0039
  static let f18Usage: UInt64 = 0x7_0000_006D
  private static let logger = Logger(
    subsystem: "app.capswitch.Capswitch",
    category: "CapsLockRemapper"
  )

  private var originalMappings: [Mapping]?

  var isApplied: Bool {
    originalMappings != nil
  }

  func apply() throws {
    guard originalMappings == nil else { return }
    let current = try readMappings()
    try setMappings(Self.replacingCapsLockMapping(in: current))
    originalMappings = current
  }

  func restore() {
    guard let originalMappings else { return }
    do {
      try setMappings(originalMappings)
      self.originalMappings = nil
    } catch {
      // Keep the backup so a later stop attempt can restore it.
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
