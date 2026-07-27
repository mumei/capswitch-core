import Carbon
import Foundation

struct KeyboardInputSource: Identifiable, Hashable, Sendable {
  let id: String
  let name: String
}

final class InputSourceService: @unchecked Sendable {
  func sources() -> [KeyboardInputSource] {
    onMain {
      guard
        let raw = TISCreateInputSourceList(nil, false)?
          .takeRetainedValue() as? [TISInputSource]
      else {
        return []
      }
      return raw.compactMap { source in
        guard
          stringProperty(source, kTISPropertyInputSourceCategory)
            == (kTISCategoryKeyboardInputSource as String),
          boolProperty(source, kTISPropertyInputSourceIsEnabled),
          boolProperty(source, kTISPropertyInputSourceIsSelectCapable),
          let id = stringProperty(
            source,
            kTISPropertyInputSourceID
          )
        else {
          return nil
        }
        return KeyboardInputSource(
          id: id,
          name: stringProperty(
            source,
            kTISPropertyLocalizedName
          ) ?? id
        )
      }
    }
  }

  func currentID() throws -> String {
    try onMain {
      guard
        let source = TISCopyCurrentKeyboardInputSource()?
          .takeRetainedValue(),
        let id = stringProperty(
          source,
          kTISPropertyInputSourceID
        )
      else {
        throw CapswitchError.modeUnavailable(
          L10n.text("input_source_mode")
        )
      }
      return id
    }
  }

  func select(id: String) throws {
    try onMain {
      guard
        let raw = TISCreateInputSourceList(nil, false)?
          .takeRetainedValue() as? [TISInputSource],
        let source = raw.first(where: {
          stringProperty($0, kTISPropertyInputSourceID) == id
        }),
        TISSelectInputSource(source) == noErr
      else {
        throw CapswitchError.modeUnavailable(
          L10n.text("input_source_mode")
        )
      }
    }
  }

  private func stringProperty(
    _ source: TISInputSource,
    _ key: CFString
  ) -> String? {
    guard let pointer = TISGetInputSourceProperty(source, key) else {
      return nil
    }
    return Unmanaged<AnyObject>.fromOpaque(pointer)
      .takeUnretainedValue() as? String
  }

  private func boolProperty(
    _ source: TISInputSource,
    _ key: CFString
  ) -> Bool {
    guard let pointer = TISGetInputSourceProperty(source, key) else {
      return false
    }
    return
      (Unmanaged<AnyObject>.fromOpaque(pointer)
      .takeUnretainedValue() as? NSNumber)?.boolValue ?? false
  }

  private func onMain<T>(_ operation: () throws -> T) rethrows -> T {
    if Thread.isMainThread {
      return try operation()
    }
    return try DispatchQueue.main.sync(execute: operation)
  }
}

struct InputSourceDriver: ModeDriver {
  let service: InputSourceService

  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .inputSource,
      displayName: L10n.text("input_source_mode"),
      summary: L10n.text("input_source_summary"),
      symbol: "character.cursor.ibeam",
      stateATitle: L10n.text("source_previous"),
      stateBTitle: L10n.text("source_next"),
      permissionNote: L10n.text("input_source_note")
    )
  }

  func readState() throws -> ToggleState {
    let sources = service.sources()
    let current = try service.currentID()
    let index = sources.firstIndex(where: { $0.id == current }) ?? 0
    return index.isMultiple(of: 2) ? .a : .b
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    try advance(by: 1)
    return try readState()
  }

  func perform(count: Int) throws -> (ToggleState, ToggleState) {
    let previous = try readState()
    try advance(by: max(1, count))
    return (previous, try readState())
  }

  func presentation(for state: ToggleState) throws -> ModePresentation {
    let sources = service.sources()
    let current = try service.currentID()
    let index = sources.firstIndex(where: { $0.id == current }) ?? 0
    let name =
      sources.first(where: { $0.id == current })?.name
      ?? current
    return ModePresentation(
      title: name,
      symbol: "character.cursor.ibeam",
      ledIsOn: true,
      signalCount: SelectionLEDPattern.pulseCount(for: index)
    )
  }

  private func advance(by count: Int) throws {
    let sources = service.sources()
    guard !sources.isEmpty else {
      throw CapswitchError.modeUnavailable(descriptor.displayName)
    }
    let current = try service.currentID()
    let index = sources.firstIndex(where: { $0.id == current }) ?? 0
    try service.select(id: sources[(index + count) % sources.count].id)
  }
}
