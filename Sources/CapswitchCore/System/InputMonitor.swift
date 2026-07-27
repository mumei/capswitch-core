import ApplicationServices
import Foundation

final class InputMonitor {
  typealias Handler = @Sendable (CapsLockInputAction) -> Void

  private var eventTap: CFMachPort?
  private var runLoopSource: CFRunLoopSource?
  private var rawCapsLockMonitor: RawCapsLockMonitor?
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
  private static let syntheticEventMarker: Int64 = 0x4350_5357

  init(
    nativeCapsLockShortcut: NativeCapsLockShortcut = .disabled,
    tapSequenceInterval: TapSequenceInterval = .standard,
    allowsMultiTapModePress: Bool = false,
    holdThreshold: TimeInterval = 0.55,
    holdRepeatInterval: TimeInterval = 0.25,
    handler: @escaping Handler
  ) {
    self.handler = handler
    self.holdThreshold = holdThreshold
    self.holdRepeatInterval = holdRepeatInterval
    usesHoldGestures = allowsMultiTapModePress
    tapRecognizer = CapsLockTapSequenceRecognizer(
      shortcut: nativeCapsLockShortcut,
      sequenceWindow: tapSequenceInterval.rawValue,
      allowsMultiTapModePress: allowsMultiTapModePress
    )
  }

  var permissionStatus: InputPermissionStatus {
    InputPermissionStatus(
      accessibilityGranted: AXIsProcessTrusted()
    )
  }

  var inputMonitoringPermissionGranted: Bool {
    RawCapsLockMonitor.permissionGranted
  }

  func requestInputMonitoringPermission() {
    _ = RawCapsLockMonitor.requestPermission()
    updateRawCapsLockMonitor()
  }

  var isRunning: Bool {
    guard let eventTap else { return false }
    return CGEvent.tapIsEnabled(tap: eventTap)
  }

  func requestPermission() {
    guard !permissionStatus.accessibilityGranted else { return }
    let options =
      [
        kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
      ] as CFDictionary
    _ = AXIsProcessTrustedWithOptions(options)
  }

  func start() throws {
    stop()
    guard permissionStatus.isReady else {
      throw CapswitchError.inputMonitorUnavailable
    }

    let mask = CGEventMask(1 << CGEventType.flagsChanged.rawValue)
    let info = Unmanaged.passUnretained(self).toOpaque()
    guard
      let tap = CGEvent.tapCreate(
        tap: .cgSessionEventTap,
        place: .headInsertEventTap,
        options: .defaultTap,
        eventsOfInterest: mask,
        callback: InputMonitor.callback,
        userInfo: info
      )
    else {
      throw CapswitchError.inputMonitorUnavailable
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
    updateRawCapsLockMonitor()
  }

  func stop() {
    pendingTapWorkItem?.cancel()
    pendingTapWorkItem = nil
    holdWorkItem?.cancel()
    holdWorkItem = nil
    holdRepeatWorkItem?.cancel()
    holdRepeatWorkItem = nil
    tapRecognizer.reset()
    isCapsLockDown = false
    isHolding = false
    rawCapsLockMonitor?.stop()
    rawCapsLockMonitor = nil
    if let eventTap {
      CGEvent.tapEnable(tap: eventTap, enable: false)
    }
    if let runLoopSource {
      CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
    }
    runLoopSource = nil
    eventTap = nil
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
    updateRawCapsLockMonitor()
  }

  func postNativeCapsLockToggle() -> Bool? {
    let targetEnabled = !nativeCapsLockIsEnabled
    guard postNativeCapsLock(enabled: targetEnabled) else {
      return nil
    }
    return targetEnabled
  }

  @discardableResult
  func postNativeCapsLock(enabled: Bool) -> Bool {
    guard let source = CGEventSource(stateID: .combinedSessionState),
      let event = CGEvent(
        keyboardEventSource: source,
        virtualKey: 57,
        keyDown: enabled
      )
    else {
      return false
    }

    event.type = .flagsChanged
    event.flags = Self.nativeCapsLockFlags(
      current: CGEventSource.flagsState(.combinedSessionState),
      enabled: enabled
    )
    event.setIntegerValueField(
      .eventSourceUserData,
      value: Self.syntheticEventMarker
    )
    event.post(tap: .cghidEventTap)
    return true
  }

  var nativeCapsLockIsEnabled: Bool {
    CGEventSource.flagsState(.combinedSessionState).contains(.maskAlphaShift)
  }

  static func nativeCapsLockFlags(
    current: CGEventFlags,
    enabled: Bool
  ) -> CGEventFlags {
    var flags = current
    if enabled {
      flags.insert(.maskAlphaShift)
    } else {
      flags.remove(.maskAlphaShift)
    }
    return flags
  }

  private func handle(_ event: CGEvent) -> Unmanaged<CGEvent>? {
    let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
    guard keyCode == 57 else {
      return Unmanaged.passUnretained(event)
    }
    if event.getIntegerValueField(.eventSourceUserData)
      == Self.syntheticEventMarker
    {
      return Unmanaged.passUnretained(event)
    }

    guard usesHoldGestures else {
      // 2状態モードはCaps Lock固有の安定したflagsChanged通知を
      // そのまま1タップとして扱う。長押し用のdown/up推定を
      // 混ぜると、解放通知のない機種で次の押下が失われる。
      registerTap()
      return nil
    }

    // 長押しはIOHIDの生down/upだけで判定する。利用できない場合は
    // 音量が下がり続ける誤動作を避け、短押しへ安全に縮退する。
    if rawCapsLockMonitor?.isRunning != true {
      registerTap()
    }

    // Capswitchが有効な間はOS標準Caps Lockへイベントを流さない。
    return nil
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

  private func updateRawCapsLockMonitor() {
    rawCapsLockMonitor?.stop()
    rawCapsLockMonitor = nil
    guard usesHoldGestures, eventTap != nil else { return }
    let monitor = RawCapsLockMonitor { [weak self] isDown in
      DispatchQueue.main.async { [weak self] in
        self?.handleRawCapsLock(isDown: isDown)
      }
    }
    guard monitor.start() else { return }
    rawCapsLockMonitor = monitor
  }

  private func handleRawCapsLock(isDown: Bool) {
    if isDown, !isCapsLockDown {
      isCapsLockDown = true
      scheduleHoldRecognition()
    } else if !isDown, isCapsLockDown {
      isCapsLockDown = false
      finishPress()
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
    return monitor.handle(event)
  }
}
