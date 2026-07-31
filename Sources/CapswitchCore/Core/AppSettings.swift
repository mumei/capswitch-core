import Combine
import Foundation

@MainActor
final class AppSettings: ObservableObject {
  private enum Key {
    static let hudEnabled = "hudEnabled"
    static let hudDuration = "hudDuration"
    static let hudPosition = "hudPosition"
    static let hudEdgeInset = "hudEdgeInset"
    static let selectedKeyboardID = "selectedKeyboardID"
    static let launchAtLogin = "launchAtLogin"
    static let monitoringPaused = "monitoringPaused"
    static let selectedModeID = "selectedModeID"
    static let ledMapping = "ledMapping"
    static let selectedAudioInputID = "selectedAudioInputID"
    static let nativeCapsLockShortcut = "nativeCapsLockShortcut"
    static let tapSequenceInterval = "tapSequenceInterval"
    static let focusOnShortcut = "focusOnShortcut"
    static let focusOffShortcut = "focusOffShortcut"
    static let shortcutMultiTap = "shortcutMultiTap"
    static let shortcutHold = "shortcutHold"
    static let shortcutHoldBehavior = "shortcutHoldBehavior"
    static let appLanguage = L10n.defaultsKey
  }

  private let defaults: UserDefaults

  @Published var appLanguage: AppLanguage {
    didSet {
      defaults.set(appLanguage.rawValue, forKey: Key.appLanguage)
      NotificationCenter.default.post(
        name: .capswitchLanguageDidChange,
        object: nil
      )
    }
  }

  @Published var hudEnabled: Bool {
    didSet { defaults.set(hudEnabled, forKey: Key.hudEnabled) }
  }

  @Published var hudDuration: Double {
    didSet { defaults.set(hudDuration, forKey: Key.hudDuration) }
  }

  @Published var hudPosition: HUDPosition {
    didSet { defaults.set(hudPosition.rawValue, forKey: Key.hudPosition) }
  }

  @Published var hudEdgeInset: Double {
    didSet { defaults.set(hudEdgeInset, forKey: Key.hudEdgeInset) }
  }

  @Published var selectedKeyboardID: UInt64 {
    didSet {
      defaults.set(String(selectedKeyboardID), forKey: Key.selectedKeyboardID)
    }
  }

  @Published var launchAtLogin: Bool {
    didSet { defaults.set(launchAtLogin, forKey: Key.launchAtLogin) }
  }

  @Published var monitoringPaused: Bool {
    didSet { defaults.set(monitoringPaused, forKey: Key.monitoringPaused) }
  }

  @Published var selectedModeID: ModeID {
    didSet { defaults.set(selectedModeID.rawValue, forKey: Key.selectedModeID) }
  }

  @Published var ledMapping: LEDMapping {
    didSet { defaults.set(ledMapping.rawValue, forKey: Key.ledMapping) }
  }

  @Published var selectedAudioInputID: UInt32 {
    didSet {
      defaults.set(
        String(selectedAudioInputID),
        forKey: Key.selectedAudioInputID
      )
    }
  }

  @Published var nativeCapsLockShortcut: NativeCapsLockShortcut {
    didSet {
      defaults.set(
        nativeCapsLockShortcut.rawValue,
        forKey: Key.nativeCapsLockShortcut
      )
    }
  }

  @Published var tapSequenceInterval: TapSequenceInterval {
    didSet {
      defaults.set(
        tapSequenceInterval.rawValue,
        forKey: Key.tapSequenceInterval
      )
    }
  }

  @Published var focusOnShortcut: String {
    didSet { defaults.set(focusOnShortcut, forKey: Key.focusOnShortcut) }
  }

  @Published var focusOffShortcut: String {
    didSet { defaults.set(focusOffShortcut, forKey: Key.focusOffShortcut) }
  }

  @Published var shortcutMultiTap: String {
    didSet { defaults.set(shortcutMultiTap, forKey: Key.shortcutMultiTap) }
  }

  @Published var shortcutHold: String {
    didSet { defaults.set(shortcutHold, forKey: Key.shortcutHold) }
  }

  @Published var shortcutHoldBehavior: ShortcutHoldBehavior {
    didSet {
      defaults.set(
        shortcutHoldBehavior.rawValue,
        forKey: Key.shortcutHoldBehavior
      )
    }
  }

  init(
    defaults: UserDefaults = .standard,
    preferredLanguages: [String] = Locale.preferredLanguages
  ) {
    self.defaults = defaults
    defaults.register(defaults: [
      Key.hudEnabled: true,
      Key.hudDuration: 1.4,
      Key.hudPosition: HUDPosition.topCenter.rawValue,
      Key.hudEdgeInset: 40.0,
      Key.selectedKeyboardID: "0",
      Key.launchAtLogin: false,
      Key.monitoringPaused: false,
      Key.selectedModeID: ModeID.fnMedia.rawValue,
      Key.ledMapping: LEDMapping.stateBOn.rawValue,
      Key.selectedAudioInputID: "0",
      Key.nativeCapsLockShortcut: NativeCapsLockShortcut.disabled.rawValue,
      Key.tapSequenceInterval: TapSequenceInterval.standard.rawValue,
      Key.focusOnShortcut: "",
      Key.focusOffShortcut: "",
      Key.shortcutMultiTap: "",
      Key.shortcutHold: "",
      Key.shortcutHoldBehavior: ShortcutHoldBehavior.once.rawValue,
    ])
    appLanguage =
      AppLanguage(
        rawValue: defaults.string(forKey: Key.appLanguage) ?? ""
      ) ?? AppLanguage.resolve(preferredLanguages: preferredLanguages)
    hudEnabled = defaults.bool(forKey: Key.hudEnabled)
    hudDuration = defaults.double(forKey: Key.hudDuration)
    hudPosition =
      HUDPosition(
        rawValue: defaults.string(forKey: Key.hudPosition)
          ?? HUDPosition.topCenter.rawValue
      ) ?? .topCenter
    hudEdgeInset = min(
      max(defaults.double(forKey: Key.hudEdgeInset), 16),
      160
    )
    selectedKeyboardID =
      UInt64(
        defaults.string(forKey: Key.selectedKeyboardID) ?? "0"
      ) ?? 0
    launchAtLogin = defaults.bool(forKey: Key.launchAtLogin)
    monitoringPaused = defaults.bool(forKey: Key.monitoringPaused)
    selectedModeID =
      ModeID(
        rawValue: defaults.string(forKey: Key.selectedModeID)
          ?? ModeID.fnMedia.rawValue
      ) ?? .fnMedia
    ledMapping =
      LEDMapping(
        rawValue: defaults.string(forKey: Key.ledMapping)
          ?? LEDMapping.stateBOn.rawValue
      ) ?? .stateBOn
    selectedAudioInputID =
      UInt32(
        defaults.string(forKey: Key.selectedAudioInputID) ?? "0"
      ) ?? 0
    nativeCapsLockShortcut =
      NativeCapsLockShortcut(
        rawValue: defaults.integer(forKey: Key.nativeCapsLockShortcut)
      ) ?? .disabled
    tapSequenceInterval =
      TapSequenceInterval(
        rawValue: defaults.double(forKey: Key.tapSequenceInterval)
      ) ?? .standard
    focusOnShortcut = defaults.string(forKey: Key.focusOnShortcut) ?? ""
    focusOffShortcut =
      defaults.string(forKey: Key.focusOffShortcut) ?? ""
    shortcutMultiTap =
      defaults.string(forKey: Key.shortcutMultiTap) ?? ""
    shortcutHold = defaults.string(forKey: Key.shortcutHold) ?? ""
    shortcutHoldBehavior =
      ShortcutHoldBehavior(
        rawValue: defaults.string(forKey: Key.shortcutHoldBehavior)
          ?? ShortcutHoldBehavior.once.rawValue
      ) ?? .once
  }
}

extension Notification.Name {
  static let capswitchLanguageDidChange = Notification.Name(
    "CapswitchLanguageDidChange"
  )
}
