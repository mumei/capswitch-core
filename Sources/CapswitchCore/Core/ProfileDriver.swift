import Foundation

final class ShortcutService: @unchecked Sendable {
  private let lock = NSLock()
  private var onShortcut: String
  private var offShortcut: String
  private var multiTapShortcut: String
  private var holdShortcut: String
  private let runShortcut: @Sendable (String) throws -> Void

  init(
    onShortcut: String = "",
    offShortcut: String = "",
    multiTapShortcut: String = "",
    holdShortcut: String = "",
    runShortcut: @escaping @Sendable (String) throws -> Void =
      { name in
        try ShortcutService.runSystemShortcut(name: name)
      }
  ) {
    self.onShortcut = onShortcut
    self.offShortcut = offShortcut
    self.multiTapShortcut = multiTapShortcut
    self.holdShortcut = holdShortcut
    self.runShortcut = runShortcut
  }

  func updateShortcuts(
    on: String,
    off: String,
    multiTap: String,
    hold: String
  ) {
    lock.lock()
    onShortcut = on
    offShortcut = off
    multiTapShortcut = multiTap
    holdShortcut = hold
    lock.unlock()
  }

  func shortcutName(for target: ToggleState) -> String {
    lock.lock()
    defer { lock.unlock() }
    return target == .b ? onShortcut : offShortcut
  }

  func runMultiTap() throws {
    try runConfigured(name: configuredMultiTapShortcut())
  }

  func runHold() throws {
    try runConfigured(name: configuredHoldShortcut())
  }

  func list() throws -> [String] {
    let output = try Self.execute(arguments: ["list"])
    return
      output
      .split(whereSeparator: \.isNewline)
      .map(String.init)
      .filter { !$0.isEmpty }
  }

  func run(name: String) throws {
    try runConfigured(name: name)
  }

  private func configuredMultiTapShortcut() -> String {
    lock.lock()
    defer { lock.unlock() }
    return multiTapShortcut
  }

  private func configuredHoldShortcut() -> String {
    lock.lock()
    defer { lock.unlock() }
    return holdShortcut
  }

  private func runConfigured(name: String) throws {
    guard !name.isEmpty else {
      throw CapswitchError.modeUnavailable(
        L10n.text("shortcut_not_assigned")
      )
    }
    try runShortcut(name)
  }

  private static func runSystemShortcut(name: String) throws {
    _ = try execute(arguments: ["run", name])
  }

  private static func execute(arguments: [String]) throws -> String {
    let process = Process()
    let output = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
    process.arguments = arguments
    process.standardOutput = output
    process.standardError = output
    try process.run()
    process.waitUntilExit()
    let data = output.fileHandleForReading.readDataToEndOfFile()
    let text = String(decoding: data, as: UTF8.self)
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard process.terminationStatus == 0 else {
      throw CapswitchError.modeUnavailable(
        text.isEmpty ? L10n.text("profile_mode") : text
      )
    }
    return text
  }
}

final class ShortcutModeDriver: ModeDriver, @unchecked Sendable {
  private let service: ShortcutService
  private let defaults: UserDefaults
  private let lock = NSLock()
  private let key = "focus.active"

  init(
    service: ShortcutService,
    defaults: UserDefaults = .standard
  ) {
    self.service = service
    self.defaults = defaults
    defaults.register(defaults: [key: false])
  }

  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .profile,
      displayName: L10n.text("profile_mode"),
      summary: L10n.text("profile_summary"),
      symbol: "command",
      stateATitle: L10n.text("shortcut_off"),
      stateBTitle: L10n.text("shortcut_on"),
      permissionNote: L10n.text("profile_note")
    )
  }

  func readState() throws -> ToggleState {
    defaults.bool(forKey: key) ? .b : .a
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    lock.lock()
    defer { lock.unlock() }
    try service.run(name: service.shortcutName(for: target))
    defaults.set(target == .b, forKey: key)
    return target
  }

  func perform(count: Int) throws -> (ToggleState, ToggleState) {
    let previous = try readState()
    guard count > 1 else {
      return (previous, try apply(previous.next))
    }
    try service.runMultiTap()
    return (previous, previous)
  }

  func performReverse(count: Int) throws -> (ToggleState, ToggleState) {
    let state = try readState()
    try service.runHold()
    return (state, state)
  }

  func presentation(for state: ToggleState) throws -> ModePresentation {
    ModePresentation(
      title: state == .b
        ? L10n.text("shortcut_on")
        : L10n.text("shortcut_off"),
      symbol: "command",
      ledIsOn: state == .b,
      signalCount: nil
    )
  }
}
