import Foundation
import IOKit.pwr_mgt

final class AwakeDriver: ModeDriver, @unchecked Sendable {
  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .awake,
      displayName: L10n.text("awake_mode"),
      summary: L10n.text("awake_summary"),
      symbol: "moon.zzz",
      stateATitle: L10n.text("sleep_allowed"),
      stateBTitle: L10n.text("sleep_prevented"),
      permissionNote: L10n.text("awake_note")
    )
  }

  private let lock = NSLock()
  private var assertionID = IOPMAssertionID(0)

  deinit {
    lock.lock()
    let assertion = assertionID
    assertionID = 0
    lock.unlock()
    if assertion != 0 {
      IOPMAssertionRelease(assertion)
    }
  }

  func readState() throws -> ToggleState {
    lock.lock()
    defer { lock.unlock() }
    return assertionID == 0 ? .a : .b
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    lock.lock()
    defer { lock.unlock() }

    if target == .a {
      if assertionID != 0 {
        let result = IOPMAssertionRelease(assertionID)
        guard result == kIOReturnSuccess else {
          throw CapswitchError.powerAssertionFailed(result)
        }
        assertionID = 0
      }
      return .a
    }

    guard assertionID == 0 else { return .b }
    var newAssertion = IOPMAssertionID(0)
    let result = IOPMAssertionCreateWithName(
      kIOPMAssertionTypeNoDisplaySleep as CFString,
      IOPMAssertionLevel(kIOPMAssertionLevelOn),
      "Capswitch Awake mode" as CFString,
      &newAssertion
    )
    guard result == kIOReturnSuccess else {
      throw CapswitchError.powerAssertionFailed(result)
    }
    assertionID = newAssertion
    return .b
  }
}
