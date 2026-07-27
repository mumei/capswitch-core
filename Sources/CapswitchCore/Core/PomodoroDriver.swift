import Foundation

final class PomodoroDriver: ModeDriver, @unchecked Sendable {
  private enum Key {
    static let deadline = "pomodoro.deadline"
    static let remaining = "pomodoro.remaining"
    static let configurationVersion = "pomodoro.configurationVersion"
  }

  private let defaults: UserDefaults
  private let duration: TimeInterval
  private let adjustmentStep: TimeInterval
  private let lock = NSLock()

  init(
    defaults: UserDefaults = .standard,
    duration: TimeInterval = 3 * 60,
    adjustmentStep: TimeInterval = 1 * 60
  ) {
    self.defaults = defaults
    self.duration = duration
    self.adjustmentStep = adjustmentStep
    defaults.register(defaults: [Key.remaining: duration])
    if defaults.integer(forKey: Key.configurationVersion) < 1 {
      if defaults.object(forKey: Key.deadline) == nil {
        defaults.set(duration, forKey: Key.remaining)
      }
      defaults.set(1, forKey: Key.configurationVersion)
    }
  }

  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .pomodoro,
      displayName: L10n.text("pomodoro_mode"),
      summary: L10n.text("pomodoro_summary"),
      symbol: "timer",
      stateATitle: L10n.text("timer_paused"),
      stateBTitle: L10n.text("timer_running"),
      permissionNote: L10n.text("pomodoro_note")
    )
  }

  func readState() throws -> ToggleState {
    lock.lock()
    defer { lock.unlock() }
    normalizeExpired()
    return defaults.object(forKey: Key.deadline) == nil ? .a : .b
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    lock.lock()
    defer { lock.unlock() }
    normalizeExpired()
    if defaults.object(forKey: Key.deadline) != nil {
      defaults.set(remainingSecondsLocked(), forKey: Key.remaining)
      defaults.removeObject(forKey: Key.deadline)
      return .a
    }
    let remaining = max(
      1,
      defaults.double(forKey: Key.remaining)
    )
    defaults.set(
      Date().addingTimeInterval(remaining).timeIntervalSince1970,
      forKey: Key.deadline
    )
    return .b
  }

  func perform(count: Int) throws -> (ToggleState, ToggleState) {
    lock.lock()
    defer { lock.unlock() }
    normalizeExpired()
    let previous: ToggleState =
      defaults.object(forKey: Key.deadline) == nil ? .a : .b

    if count > 1 {
      let increase = adjustmentStep
      if let deadline = defaults.object(
        forKey: Key.deadline
      ) as? Double {
        defaults.set(deadline + increase, forKey: Key.deadline)
        return (previous, .b)
      }
      let wholeMinutes =
        floor(
          remainingSecondsLocked() / 60
        ) * 60
      defaults.set(
        wholeMinutes + increase,
        forKey: Key.remaining
      )
      return (previous, .a)
    }

    if defaults.object(forKey: Key.deadline) != nil {
      defaults.set(remainingSecondsLocked(), forKey: Key.remaining)
      defaults.removeObject(forKey: Key.deadline)
      return (previous, .a)
    }
    defaults.set(
      Date().addingTimeInterval(
        max(1, remainingSecondsLocked())
      ).timeIntervalSince1970,
      forKey: Key.deadline
    )
    return (previous, .b)
  }

  func performReverse(count: Int) throws -> (ToggleState, ToggleState) {
    lock.lock()
    defer { lock.unlock() }
    normalizeExpired()
    let previous: ToggleState =
      defaults.object(forKey: Key.deadline) == nil ? .a : .b
    guard previous == .a else {
      return (previous, previous)
    }
    let decrease = adjustmentStep * Double(max(1, count))
    let wholeMinutes =
      floor(
        remainingSecondsLocked() / 60
      ) * 60
    defaults.set(
      max(adjustmentStep, wholeMinutes - decrease),
      forKey: Key.remaining
    )
    return (previous, .a)
  }

  func presentation(for state: ToggleState) throws -> ModePresentation {
    lock.lock()
    defer { lock.unlock() }
    normalizeExpired()
    let remaining = Int(ceil(remainingSecondsLocked()))
    let minutes = remaining / 60
    let seconds = remaining % 60
    return ModePresentation(
      title: String(format: "%02d:%02d", minutes, seconds),
      symbol: state == .b ? "timer" : "pause.fill",
      ledIsOn: state == .b,
      signalCount: nil
    )
  }

  func timerStatus() -> (isRunning: Bool, remainingSeconds: TimeInterval) {
    lock.lock()
    defer { lock.unlock() }
    normalizeExpired()
    return (
      defaults.object(forKey: Key.deadline) != nil,
      remainingSecondsLocked()
    )
  }

  static func ledBlinkIntervalMilliseconds(
    remainingSeconds: TimeInterval
  ) -> Int {
    switch max(0, remainingSeconds) {
    case 120...:
      return 900
    case 60..<120:
      return 600
    case 30..<60:
      return 350
    case 10..<30:
      return 200
    default:
      return 100
    }
  }

  private func remainingSecondsLocked() -> TimeInterval {
    if let deadline = defaults.object(forKey: Key.deadline) as? Double {
      return max(0, deadline - Date().timeIntervalSince1970)
    }
    let stored = defaults.double(forKey: Key.remaining)
    return stored > 0 ? stored : duration
  }

  private func normalizeExpired() {
    guard defaults.object(forKey: Key.deadline) != nil,
      remainingSecondsLocked() <= 0
    else {
      return
    }
    defaults.removeObject(forKey: Key.deadline)
    defaults.set(duration, forKey: Key.remaining)
  }
}
