import CapswitchHID
import Foundation

struct FnMediaDriver: ModeDriver {
  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .fnMedia,
      displayName: L10n.text("fn_mode"),
      summary: L10n.text("fn_summary"),
      symbol: "keyboard.badge.ellipsis",
      stateATitle: L10n.text("media_controls"),
      stateBTitle: L10n.text("function_input"),
      permissionNote: nil
    )
  }

  func readState() throws -> ToggleState {
    var value: Int32 = 0
    let result = capswitch_fn_read(&value)
    guard result == CAPSWITCH_OK else {
      throw CapswitchError.fnReadFailed(result)
    }
    return value == 0 ? .a : .b
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    let value: Int32 = target == .b ? 1 : 0
    let result = capswitch_fn_write(value)
    guard result == CAPSWITCH_OK else {
      throw CapswitchError.fnWriteFailed(result)
    }

    persistSystemPreference(target)
    let observed = try readState()
    guard observed == target else {
      throw CapswitchError.fnVerificationFailed(
        expected: target,
        observed: observed
      )
    }
    return observed
  }

  private func persistSystemPreference(_ state: ToggleState) {
    let enabled = state == .b
    CFPreferencesSetAppValue(
      "fnState" as CFString,
      enabled as CFBoolean,
      "com.apple.keyboard" as CFString
    )
    CFPreferencesAppSynchronize("com.apple.keyboard" as CFString)

    DistributedNotificationCenter.default().postNotificationName(
      Notification.Name("com.apple.keyboard.fnstatedidchange"),
      object: nil,
      userInfo: ["state": enabled],
      deliverImmediately: true
    )
  }
}
