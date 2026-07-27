import Foundation

enum CapsLockTapDecision: Equatable, Sendable {
  case pending(sequenceID: UInt64)
  case action(CapsLockInputAction)
  case ignored
}

struct CapsLockTapSequenceRecognizer: Sendable {
  static let cooldown: TimeInterval = 0.35

  private(set) var shortcut: NativeCapsLockShortcut
  private(set) var sequenceWindow: TimeInterval
  private(set) var allowsMultiTapModePress: Bool
  private var tapCount = 0
  private var cooldownUntil: UInt64 = 0
  private var sequenceID: UInt64 = 0

  init(
    shortcut: NativeCapsLockShortcut,
    sequenceWindow: TimeInterval = TapSequenceInterval.standard.rawValue,
    allowsMultiTapModePress: Bool = false
  ) {
    self.shortcut = shortcut
    self.sequenceWindow = sequenceWindow
    self.allowsMultiTapModePress = allowsMultiTapModePress
  }

  mutating func updateShortcut(_ shortcut: NativeCapsLockShortcut) {
    self.shortcut = shortcut
    reset()
  }

  mutating func updateSequenceWindow(_ sequenceWindow: TimeInterval) {
    self.sequenceWindow = sequenceWindow
    reset()
  }

  mutating func updateAllowsMultiTapModePress(_ enabled: Bool) {
    allowsMultiTapModePress = enabled
    reset()
  }

  mutating func registerTap(at now: UInt64) -> CapsLockTapDecision {
    guard now >= cooldownUntil else {
      return .ignored
    }
    guard let nativeTapCount = shortcut.tapCount else {
      if allowsMultiTapModePress {
        tapCount += 1
        sequenceID &+= 1
        return .pending(sequenceID: sequenceID)
      }
      return .action(.modePress(count: 1))
    }

    tapCount += 1
    guard tapCount >= nativeTapCount else {
      sequenceID &+= 1
      return .pending(sequenceID: sequenceID)
    }

    tapCount = 0
    sequenceID &+= 1
    cooldownUntil = now &+ Self.nanoseconds(Self.cooldown)
    return .action(.nativeCapsLockToggle)
  }

  mutating func flushPendingTaps(
    sequenceID expectedSequenceID: UInt64
  ) -> CapsLockInputAction? {
    guard sequenceID == expectedSequenceID, tapCount > 0 else {
      return nil
    }
    let completedTapCount = tapCount
    defer {
      tapCount = 0
      sequenceID &+= 1
    }
    // モード切替は単押しだけに割り当てる。規定回数に届かなかった
    // 複数回の押下は未成立の連打として消費し、モードへ渡さない。
    guard allowsMultiTapModePress || completedTapCount == 1 else {
      return nil
    }
    return .modePress(count: completedTapCount)
  }

  mutating func reset() {
    tapCount = 0
    cooldownUntil = 0
    sequenceID &+= 1
  }

  private static func nanoseconds(_ interval: TimeInterval) -> UInt64 {
    UInt64(interval * 1_000_000_000)
  }
}
