import ApplicationServices
import CapswitchHID
import Foundation
import OSLog

final class InputMonitor {
  typealias Handler = @Sendable (CapsLockInputAction) -> Void
  typealias NativeCapsLockStateReader = () -> Bool?
  typealias NativeCapsLockStateWriter = (Bool) -> Bool

  private var eventTap: CFMachPort?
  private var runLoopSource: CFRunLoopSource?
  private let capsLockRemapper = CapsLockRemapper()
  private let handler: Handler
  private var pendingTapWorkItem: DispatchWorkItem?
  private var holdWorkItem: DispatchWorkItem?
  private var holdRepeatWorkItem: DispatchWorkItem?
  private var tapRecognizer: CapsLockTapSequenceRecognizer
  private var usesHoldGestures: Bool
  private var isCapsLockDown = false
  private var isHolding = false
  private let holdThreshold: TimeInterval
  private let holdRepeatInterval: TimeInterval
  private let nativeCapsLockStateReader: NativeCapsLockStateReader
  private let nativeCapsLockStateWriter: NativeCapsLockStateWriter
  private static let syntheticEventMarker: Int64 = 0x4350_5357
  private static let remappedCapsLockKeyCode: Int64 = 79
  private static let logger = Logger(
    subsystem: "app.capswitch.Capswitch",
    category: "InputMonitor"
  )

  init(
    nativeCapsLockShortcut: NativeCapsLockShortcut = .disabled,
    tapSequenceInterval: TapSequenceInterval = .standard,
    allowsMultiTapModePress: Bool = false,
    holdThreshold: TimeInterval = 0.55,
    holdRepeatInterval: TimeInterval = 0.25,
    nativeCapsLockStateReader: @escaping NativeCapsLockStateReader =
      InputMonitor.readNativeCapsLockState,
    nativeCapsLockStateWriter: @escaping NativeCapsLockStateWriter =
      InputMonitor.writeNativeCapsLockState,
    handler: @escaping Handler
  ) {
    self.handler = handler
    self.holdThreshold = holdThreshold
    self.holdRepeatInterval = holdRepeatInterval
    self.nativeCapsLockStateReader = nativeCapsLockStateReader
    self.nativeCapsLockStateWriter = nativeCapsLockStateWriter
    usesHoldGestures = allowsMultiTapModePress
    tapRecognizer = CapsLockTapSequenceRecognizer(
      shortcut: nativeCapsLockShortcut,
      sequenceWindow: tapSequenceInterval.rawValue,
      allowsMultiTapModePress: allowsMultiTapModePress
    )
  }

  var permissionStatus: InputPermissionStatus {
    InputPermissionStatus(accessibilityGranted: AXIsProcessTrusted())
  }

  var verifiedPermissionStatus: InputPermissionStatus {
    let reportedStatus = permissionStatus
    guard reportedStatus.accessibilityGranted else {
      return reportedStatus
    }
    guard let probe = makeEventTap() else {
      return InputPermissionStatus(accessibilityGranted: false)
    }
    CFMachPortInvalidate(probe)
    return reportedStatus
  }

  var isRunning: Bool {
    guard let eventTap else { return false }
    return CGEvent.tapIsEnabled(tap: eventTap)
  }

  @discardableResult
  func requestPermission() -> Bool {
    let reportedStatus = permissionStatus
    let effectiveStatus = verifiedPermissionStatus
    guard Self.shouldRequestAccessibilityPermission(
      reportedStatus: reportedStatus,
      effectiveStatus: effectiveStatus
    ) else {
      return false
    }
    let options =
      [
        kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
      ] as CFDictionary
    _ = AXIsProcessTrustedWithOptions(options)
    return true
  }

  static func shouldRequestAccessibilityPermission(
    reportedStatus: InputPermissionStatus,
    effectiveStatus: InputPermissionStatus
  ) -> Bool {
    !reportedStatus.accessibilityGranted
      || !effectiveStatus.accessibilityGranted
  }

  func start() throws {
    guard stop() else {
      throw CapswitchError.inputMonitorUnavailable
    }
    let currentPermissionStatus = permissionStatus
    Self.logger.info(
      "Starting input monitor accessibility=\(currentPermissionStatus.accessibilityGranted)"
    )
    guard currentPermissionStatus.isReady else {
      Self.logger.error("Input monitor start rejected because permission is missing")
      throw CapswitchError.accessibilityPermissionUnavailable
    }

    guard let tap = makeEventTap() else {
      Self.logger.error("CGEvent.tapCreate returned nil")
      throw CapswitchError.accessibilityPermissionUnavailable
    }

    let source = CFMachPortCreateRunLoopSource(
      kCFAllocatorDefault,
      tap,
      0
    )
    eventTap = tap
    runLoopSource = source
    CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
    CGEvent.tapEnable(tap: tap, enable: true)
    guard CGEvent.tapIsEnabled(tap: tap) else {
      Self.logger.error("CGEvent tap remained disabled after enabling")
      stop()
      throw CapswitchError.accessibilityPermissionUnavailable
    }
    do {
      try capsLockRemapper.apply()
      Self.logger.info("Input monitor started")
    } catch {
      Self.logger.error(
        "Caps Lock remap failed: \(error.localizedDescription, privacy: .public)"
      )
      stop()
      throw error
    }
  }

  @discardableResult
  func stop() -> Bool {
    pendingTapWorkItem?.cancel()
    pendingTapWorkItem = nil
    holdWorkItem?.cancel()
    holdWorkItem = nil
    holdRepeatWorkItem?.cancel()
    holdRepeatWorkItem = nil
    tapRecognizer.reset()
    isCapsLockDown = false
    isHolding = false
    if let eventTap {
      CGEvent.tapEnable(tap: eventTap, enable: false)
    }
    if let runLoopSource {
      CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
    }
    runLoopSource = nil
    eventTap = nil
    let restored = capsLockRemapper.restore()
    if !restored {
      Self.logger.error(
        "Input monitor stopped, but Caps Lock mapping restoration failed"
      )
    }
    return restored
  }

  func updateNativeCapsLockShortcut(_ shortcut: NativeCapsLockShortcut) {
    pendingTapWorkItem?.cancel()
    pendingTapWorkItem = nil
    tapRecognizer.updateShortcut(shortcut)
  }

  func updateTapSequenceInterval(_ interval: TapSequenceInterval) {
    pendingTapWorkItem?.cancel()
    pendingTapWorkItem = nil
    tapRecognizer.updateSequenceWindow(interval.rawValue)
  }

  func updateAllowsMultiTapModePress(_ enabled: Bool) {
    pendingTapWorkItem?.cancel()
    pendingTapWorkItem = nil
    holdWorkItem?.cancel()
    holdWorkItem = nil
    holdRepeatWorkItem?.cancel()
    holdRepeatWorkItem = nil
    isCapsLockDown = false
    isHolding = false
    usesHoldGestures = enabled
    tapRecognizer.updateAllowsMultiTapModePress(enabled)
  }

  func postNativeCapsLockToggle() -> Bool? {
    guard let currentEnabled = nativeCapsLockStateReader() else {
      return nil
    }
    let targetEnabled = !currentEnabled
    guard postNativeCapsLock(enabled: targetEnabled) else {
      return nil
    }
    return targetEnabled
  }

  @discardableResult
  func postNativeCapsLock(enabled: Bool) -> Bool {
    guard nativeCapsLockStateWriter(enabled) else { return false }
    return nativeCapsLockStateReader() == enabled
  }

  var nativeCapsLockIsEnabled: Bool {
    nativeCapsLockStateReader()
      ?? CGEventSource.flagsState(.combinedSessionState)
        .contains(.maskAlphaShift)
  }

  private static func readNativeCapsLockState() -> Bool? {
    var value: Int32 = 0
    guard capswitch_caps_lock_read(&value) == CAPSWITCH_OK else {
      return nil
    }
    return value != 0
  }

  private static func writeNativeCapsLockState(_ enabled: Bool) -> Bool {
    capswitch_caps_lock_write(enabled ? 1 : 0) == CAPSWITCH_OK
  }

  private func handle(
    type: CGEventType,
    event: CGEvent
  ) -> Unmanaged<CGEvent>? {
    let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
    if keyCode == Self.remappedCapsLockKeyCode,
      type == .keyDown || type == .keyUp
    {
      handleRemappedCapsLock(type: type, event: event)
      return nil
    }

    guard keyCode == 57, type == .flagsChanged else {
      return Unmanaged.passUnretained(event)
    }
    if event.getIntegerValueField(.eventSourceUserData)
      == Self.syntheticEventMarker
    {
      return Unmanaged.passUnretained(event)
    }

    // Capswitchが明示的に生成した標準Caps Lockイベント以外は破棄する。
    return nil
  }

  private func makeEventTap() -> CFMachPort? {
    let mask =
      CGEventMask(1 << CGEventType.flagsChanged.rawValue)
      | CGEventMask(1 << CGEventType.keyDown.rawValue)
      | CGEventMask(1 << CGEventType.keyUp.rawValue)
    return CGEvent.tapCreate(
      tap: .cgSessionEventTap,
      place: .headInsertEventTap,
      options: .defaultTap,
      eventsOfInterest: mask,
      callback: InputMonitor.callback,
      userInfo: Unmanaged.passUnretained(self).toOpaque()
    )
  }

  private func handleRemappedCapsLock(
    type: CGEventType,
    event: CGEvent
  ) {
    if type == .keyDown {
      guard
        event.getIntegerValueField(.keyboardEventAutorepeat) == 0
      else {
        return
      }
      if usesHoldGestures {
        guard !isCapsLockDown else { return }
        isCapsLockDown = true
        scheduleHoldRecognition()
      } else {
        registerTap()
      }
    } else if usesHoldGestures, isCapsLockDown {
      isCapsLockDown = false
      finishPress()
    }
  }

  private func registerTap() {
    let now = DispatchTime.now().uptimeNanoseconds
    pendingTapWorkItem?.cancel()
    pendingTapWorkItem = nil
    switch tapRecognizer.registerTap(at: now) {
    case .action(let action):
      handler(action)
    case .pending(let sequenceID):
      schedulePendingTapFlush(sequenceID: sequenceID)
    case .ignored:
      break
    }
  }

  private func scheduleHoldRecognition() {
    holdWorkItem?.cancel()
    let workItem = DispatchWorkItem { [weak self] in
      guard let self, isCapsLockDown else { return }
      holdWorkItem = nil
      isHolding = true
      pendingTapWorkItem?.cancel()
      pendingTapWorkItem = nil
      tapRecognizer.reset()
      handler(.modeHoldBegan)
      scheduleHoldRepeat()
    }
    holdWorkItem = workItem
    DispatchQueue.main.asyncAfter(
      deadline: .now() + holdThreshold,
      execute: workItem
    )
  }

  private func scheduleHoldRepeat() {
    holdRepeatWorkItem?.cancel()
    let workItem = DispatchWorkItem { [weak self] in
      guard let self, isCapsLockDown, isHolding else { return }
      handler(.modeHoldRepeat)
      scheduleHoldRepeat()
    }
    holdRepeatWorkItem = workItem
    DispatchQueue.main.asyncAfter(
      deadline: .now() + holdRepeatInterval,
      execute: workItem
    )
  }

  private func finishPress() {
    holdWorkItem?.cancel()
    holdWorkItem = nil
    holdRepeatWorkItem?.cancel()
    holdRepeatWorkItem = nil
    if isHolding {
      isHolding = false
      handler(.modeHoldEnded)
    } else {
      registerTap()
    }
  }

  private func schedulePendingTapFlush(sequenceID: UInt64) {
    let workItem = DispatchWorkItem { [weak self] in
      guard let self else { return }
      pendingTapWorkItem = nil
      guard
        let action = tapRecognizer.flushPendingTaps(
          sequenceID: sequenceID
        )
      else {
        return
      }
      handler(action)
    }
    pendingTapWorkItem = workItem
    DispatchQueue.main.asyncAfter(
      deadline: .now() + tapRecognizer.sequenceWindow,
      execute: workItem
    )
  }

  private static let callback: CGEventTapCallBack = {
    _,
    type,
    event,
    userInfo in
    guard let userInfo else {
      return Unmanaged.passUnretained(event)
    }
    let monitor = Unmanaged<InputMonitor>
      .fromOpaque(userInfo)
      .takeUnretainedValue()

    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
      if let tap = monitor.eventTap {
        CGEvent.tapEnable(tap: tap, enable: true)
      }
      return Unmanaged.passUnretained(event)
    }
    return monitor.handle(type: type, event: event)
  }
}
