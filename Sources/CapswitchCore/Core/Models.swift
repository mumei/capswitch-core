import Foundation

enum ToggleState: String, Codable, CaseIterable, Sendable {
  case a
  case b

  var next: ToggleState {
    self == .a ? .b : .a
  }

}

enum NativeCapsLockShortcut: Int, Codable, CaseIterable, Identifiable, Sendable {
  case disabled = 0
  case threeTaps = 3
  case fourTaps = 4
  case fiveTaps = 5

  var id: Int { rawValue }

  var title: String {
    switch self {
    case .disabled:
      return L10n.text("disabled")
    case .threeTaps:
      return L10n.text("three_taps")
    case .fourTaps:
      return L10n.text("four_taps")
    case .fiveTaps:
      return L10n.text("five_taps")
    }
  }

  var tapCount: Int? {
    self == .disabled ? nil : rawValue
  }
}

enum TapSequenceInterval: Double, Codable, CaseIterable, Identifiable, Sendable {
  case veryFast = 0.2
  case standard = 0.3
  case relaxed = 0.4
  case slow = 0.5
  case slower = 0.6
  case verySlow = 0.7
  case maximum = 0.8

  var id: Double { rawValue }

  var title: String {
    L10n.text("seconds_short", rawValue)
  }
}

enum CapsLockInputAction: Equatable, Sendable {
  case modePress(count: Int)
  case modeHoldBegan
  case modeHoldRepeat
  case modeHoldEnded
  case nativeCapsLockToggle
}

struct ModePresentation: Equatable, Sendable {
  let title: String
  let symbol: String
  let ledIsOn: Bool
  let signalCount: Int?
  let ledLevel: Double?

  init(
    title: String,
    symbol: String,
    ledIsOn: Bool,
    signalCount: Int?,
    ledLevel: Double? = nil
  ) {
    self.title = title
    self.symbol = symbol
    self.ledIsOn = ledIsOn
    self.signalCount = signalCount
    self.ledLevel = ledLevel
  }
}

enum SelectionLEDPattern {
  static func pulseCount(for index: Int) -> Int {
    max(1, index + 1)
  }
}

enum LEDFeedbackPattern: Equatable, Sendable {
  case steady(isOn: Bool)
  case pulseTrain(
    count: Int,
    onMilliseconds: Int,
    offMilliseconds: Int,
    cyclePauseMilliseconds: Int
  )
  case speed(intervalMilliseconds: Int)
}

enum ModeLEDPattern {
  static let shortPulseMilliseconds = 120
  static let cyclePauseMilliseconds = 1_000

  static func selection(signalCount: Int) -> LEDFeedbackPattern {
    .pulseTrain(
      count: max(1, signalCount),
      onMilliseconds: shortPulseMilliseconds,
      offMilliseconds: shortPulseMilliseconds,
      cyclePauseMilliseconds: cyclePauseMilliseconds
    )
  }

  static func volume(level: Double) -> LEDFeedbackPattern {
    let normalized = max(0, min(1, level))
    if normalized <= 0.001 {
      return .steady(isOn: false)
    }
    if normalized >= 0.999 {
      return .steady(isOn: true)
    }
    return .speed(
      intervalMilliseconds: Int(
        (900 - normalized * 780).rounded()
      )
    )
  }
}

enum ShortcutHoldBehavior: String, Codable, CaseIterable, Identifiable, Sendable {
  case once
  case continuous

  var id: String { rawValue }

  var title: String {
    switch self {
    case .once:
      return L10n.text("shortcut_hold_once")
    case .continuous:
      return L10n.text("shortcut_hold_continuous")
    }
  }
}

enum LEDMapping: String, Codable, CaseIterable, Sendable {
  case stateAOn
  case stateBOn

  func isOn(for state: ToggleState) -> Bool {
    switch self {
    case .stateAOn:
      return state == .a
    case .stateBOn:
      return state == .b
    }
  }

  func onTitle(in mode: ModeDescriptor) -> String {
    self == .stateAOn ? mode.stateATitle : mode.stateBTitle
  }

  func offTitle(in mode: ModeDescriptor) -> String {
    self == .stateAOn ? mode.stateBTitle : mode.stateATitle
  }
}

enum HUDPosition: String, Codable, CaseIterable, Identifiable, Sendable {
  case topRight = "top-right"
  case topCenter = "top-center"
  case topLeft = "top-left"
  case bottomRight = "bottom-right"
  case bottomCenter = "bottom-center"
  case bottomLeft = "bottom-left"
  case center

  var id: String { rawValue }

  var title: String {
    switch self {
    case .topRight: return L10n.text("top_right")
    case .topCenter: return L10n.text("top_center")
    case .topLeft: return L10n.text("top_left")
    case .bottomRight: return L10n.text("bottom_right")
    case .bottomCenter: return L10n.text("bottom_center")
    case .bottomLeft: return L10n.text("bottom_left")
    case .center: return L10n.text("center")
    }
  }
}

enum ModeID: String, Codable, CaseIterable, Identifiable, Sendable {
  case fnMedia = "fn-media"
  case microphone = "mic-mute"
  case speakerMute = "speaker-mute"
  case volume = "volume-controller"
  case audioOutput = "audio-output"
  case inputSource = "input-source"
  case pomodoro = "timer-pomodoro"
  case profile = "profile-selector"
  case appearance = "light-dark"
  case awake = "normal-awake"

  var id: String { rawValue }

  var ledBehavior: ModeLEDBehavior {
    switch self {
    case .fnMedia, .microphone, .speakerMute, .profile, .appearance, .awake:
      return .binaryMapped
    case .volume:
      return .volumeSpeed
    case .audioOutput, .inputSource:
      return .selectionPulseCount
    case .pomodoro:
      return .timerDeadlineSpeed
    }
  }
}

enum ModeLEDBehavior: Equatable, Sendable {
  case binaryMapped
  case volumeSpeed
  case selectionPulseCount
  case timerDeadlineSpeed
}

struct ModeDescriptor: Identifiable, Equatable, Sendable {
  let id: ModeID
  let displayName: String
  let summary: String
  let symbol: String
  let stateATitle: String
  let stateBTitle: String
  let permissionNote: String?

  func title(for state: ToggleState) -> String {
    state == .a ? stateATitle : stateBTitle
  }

  var usesBinaryLEDMapping: Bool {
    id.ledBehavior == .binaryMapped
  }

  func hudTitle(for state: ToggleState) -> String {
    switch (id, state) {
    case (.fnMedia, .a): return L10n.text("media_hud")
    case (.fnMedia, .b): return L10n.text("function_hud")
    case (.microphone, .a): return L10n.text("mic_on")
    case (.microphone, .b): return L10n.text("muted")
    case (.speakerMute, .a): return L10n.text("sound_on")
    case (.speakerMute, .b): return L10n.text("speaker_muted")
    case (.volume, _): return title(for: state)
    case (.audioOutput, _): return title(for: state)
    case (.inputSource, _): return title(for: state)
    case (.pomodoro, _): return title(for: state)
    case (.profile, _): return title(for: state)
    case (.appearance, .a): return L10n.text("light_hud")
    case (.appearance, .b): return L10n.text("dark_hud")
    case (.awake, .a): return L10n.text("sleep_allowed_hud")
    case (.awake, .b): return L10n.text("sleep_prevented_hud")
    }
  }

  func hudSymbol(for state: ToggleState) -> String {
    switch (id, state) {
    case (.awake, .a):
      return "moon.zzz"
    case (.awake, .b):
      return "eye.fill"
    case (.speakerMute, .a):
      return "speaker.wave.2.fill"
    case (.speakerMute, .b):
      return "speaker.slash.fill"
    default:
      return symbol
    }
  }
}

enum AppHealth: Equatable, Sendable {
  case ready
  case paused
  case permissionRequired
  case degraded(String)

  var title: String {
    switch self {
    case .ready: return L10n.text("healthy")
    case .paused: return L10n.text("paused")
    case .permissionRequired: return L10n.text("permission_required")
    case .degraded: return L10n.text("degraded")
    }
  }
}

enum AppRuntimeStatus: Equatable, Sendable {
  case running
  case runningDegraded(String)
  case paused
  case stoppedPermission(String)
  case stoppedLicense
  case stopped(String?)

  static func resolve(
    userPaused: Bool,
    missingPermissionTitle: String?,
    licensePermitsCapture: Bool,
    inputMonitorRunning: Bool,
    health: AppHealth
  ) -> AppRuntimeStatus {
    guard !userPaused else {
      return .paused
    }
    guard let missingPermissionTitle else {
      return resolveWithPermissionsReady(
        licensePermitsCapture: licensePermitsCapture,
        inputMonitorRunning: inputMonitorRunning,
        health: health
      )
    }
    return .stoppedPermission(missingPermissionTitle)
  }

  private static func resolveWithPermissionsReady(
    licensePermitsCapture: Bool,
    inputMonitorRunning: Bool,
    health: AppHealth
  ) -> AppRuntimeStatus {
    guard licensePermitsCapture else {
      return .stoppedLicense
    }
    if inputMonitorRunning {
      if case .degraded(let message) = health {
        return .runningDegraded(message)
      }
      return .running
    }
    if case .degraded(let message) = health {
      return .stopped(message)
    }
    return .stopped(nil)
  }

  var title: String {
    switch self {
    case .running:
      return L10n.text("running")
    case .runningDegraded:
      return L10n.text("running_degraded")
    case .paused:
      return L10n.text("paused")
    case .stoppedPermission(let permissionTitle):
      return L10n.text(
        "stopped_permission_named",
        permissionTitle
      )
    case .stoppedLicense:
      return L10n.text("stopped_license")
    case .stopped:
      return L10n.text("stopped")
    }
  }

  var detail: String? {
    switch self {
    case .runningDegraded(let message), .stopped(.some(let message)):
      return message
    case .running, .paused, .stoppedPermission, .stoppedLicense, .stopped(nil):
      return nil
    }
  }

  var symbolName: String {
    switch self {
    case .running:
      return "checkmark.circle.fill"
    case .runningDegraded:
      return "exclamationmark.circle.fill"
    case .paused:
      return "pause.circle.fill"
    case .stoppedPermission, .stoppedLicense:
      return "lock.circle.fill"
    case .stopped:
      return "pause.circle.fill"
    }
  }
}

struct KeyboardDevice: Identifiable, Hashable, Sendable {
  let id: UInt64
  let name: String
}

struct ToggleResult: Equatable, Sendable {
  let previous: ToggleState
  let current: ToggleState
  let changedAt: Date
  let ledSynchronized: Bool
  let presentation: ModePresentation
}

struct InputPermissionStatus: Equatable, Sendable {
  let accessibilityGranted: Bool

  static func requiresRestartAfterPermissionRemoval(
    reportedStatus: Self,
    effectiveStatus: Self
  ) -> Bool {
    reportedStatus.accessibilityGranted
      && !effectiveStatus.accessibilityGranted
  }

  func invalidatedByMonitor(_ monitorRejectedAccess: Bool) -> Self {
    Self(
      accessibilityGranted:
        accessibilityGranted && !monitorRejectedAccess
    )
  }

  var isReady: Bool {
    accessibilityGranted
  }

  var nextRequiredTitle: String? {
    accessibilityGranted ? nil : "アクセシビリティ"
  }
}

enum CapswitchError: LocalizedError, Equatable {
  case accessibilityPermissionUnavailable
  case inputMonitorUnavailable
  case fnReadFailed(Int32)
  case fnWriteFailed(Int32)
  case fnVerificationFailed(expected: ToggleState, observed: ToggleState)
  case modeUnavailable(String)
  case microphoneUnavailable
  case microphoneDeviceNotSelected
  case microphoneMuteUnsupported
  case audioOperationFailed(Int32)
  case appearanceAutomationFailed(String)
  case powerAssertionFailed(Int32)
  case ledDeviceUnavailable
  case ledReadFailed(Int32)
  case ledWriteFailed(Int32)

  var errorDescription: String? {
    switch self {
    case .accessibilityPermissionUnavailable:
      return "アクセシビリティの許可が必要です。"
    case .inputMonitorUnavailable:
      return "Caps Lockを監視できません。"
    case .fnReadFailed(let code):
      return "Fn状態を読み取れませんでした（\(code)）。"
    case .fnWriteFailed(let code):
      return "Fn状態を変更できませんでした（\(code)）。"
    case .fnVerificationFailed(let expected, let observed):
      return "Fn / Mediaの切替確認に失敗しました（期待: \(expected.rawValue)、実際: \(observed.rawValue)）。"
    case .modeUnavailable(let mode):
      return "\(mode)モードを利用できません。"
    case .microphoneUnavailable:
      return "既定の入力デバイスが見つかりません。"
    case .microphoneDeviceNotSelected:
      return "Mic / Muteで使う入力デバイスを選択してください。"
    case .microphoneMuteUnsupported:
      return "現在の入力デバイスはソフトウェアミュートに対応していません。"
    case .audioOperationFailed(let code):
      return "マイク状態を変更できませんでした（\(code)）。"
    case .appearanceAutomationFailed(let message):
      return "外観を変更できませんでした。システムイベントの自動操作を許可してください。\(message)"
    case .powerAssertionFailed(let code):
      return "スリープ抑止を変更できませんでした（\(code)）。"
    case .ledDeviceUnavailable:
      return "Caps Lock LEDを持つキーボードが見つかりません。"
    case .ledReadFailed(let code):
      return "LED状態を読み取れませんでした（\(code)）。"
    case .ledWriteFailed(let code):
      return "LEDを変更できませんでした（\(code)）。"
    }
  }
}
