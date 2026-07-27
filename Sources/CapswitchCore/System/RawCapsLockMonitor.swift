import Foundation
import IOKit.hid
import IOKit.hidsystem

final class RawCapsLockMonitor {
  typealias Handler = (Bool) -> Void

  private var manager: IOHIDManager?
  private let handler: Handler

  init(handler: @escaping Handler) {
    self.handler = handler
  }

  var isRunning: Bool {
    manager != nil
  }

  static var permissionGranted: Bool {
    IOHIDCheckAccess(kIOHIDRequestTypeListenEvent)
      == kIOHIDAccessTypeGranted
  }

  @discardableResult
  static func requestPermission() -> Bool {
    IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)
  }

  func start() -> Bool {
    stop()
    guard Self.permissionGranted || Self.requestPermission() else {
      return false
    }

    let manager = IOHIDManagerCreate(
      kCFAllocatorDefault,
      IOOptionBits(kIOHIDOptionsTypeNone)
    )
    let matching: [String: Any] = [
      kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop,
      kIOHIDDeviceUsageKey: kHIDUsage_GD_Keyboard,
    ]
    IOHIDManagerSetDeviceMatching(manager, matching as CFDictionary)
    IOHIDManagerRegisterInputValueCallback(
      manager,
      Self.callback,
      Unmanaged.passUnretained(self).toOpaque()
    )
    IOHIDManagerScheduleWithRunLoop(
      manager,
      CFRunLoopGetMain(),
      CFRunLoopMode.commonModes.rawValue
    )
    guard
      IOHIDManagerOpen(
        manager,
        IOOptionBits(kIOHIDOptionsTypeNone)
      ) == kIOReturnSuccess
    else {
      IOHIDManagerUnscheduleFromRunLoop(
        manager,
        CFRunLoopGetMain(),
        CFRunLoopMode.commonModes.rawValue
      )
      return false
    }
    self.manager = manager
    return true
  }

  func stop() {
    guard let manager else { return }
    IOHIDManagerUnscheduleFromRunLoop(
      manager,
      CFRunLoopGetMain(),
      CFRunLoopMode.commonModes.rawValue
    )
    IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
    self.manager = nil
  }

  private func handle(_ value: IOHIDValue) {
    let element = IOHIDValueGetElement(value)
    guard IOHIDElementGetUsagePage(element) == kHIDPage_KeyboardOrKeypad,
      IOHIDElementGetUsage(element) == kHIDUsage_KeyboardCapsLock
    else {
      return
    }
    handler(IOHIDValueGetIntegerValue(value) != 0)
  }

  private static let callback: IOHIDValueCallback = {
    context,
    result,
    _,
    value in
    guard result == kIOReturnSuccess, let context else { return }
    Unmanaged<RawCapsLockMonitor>
      .fromOpaque(context)
      .takeUnretainedValue()
      .handle(value)
  }
}
