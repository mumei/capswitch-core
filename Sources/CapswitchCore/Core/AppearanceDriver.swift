import AppKit
import Foundation

struct AppearanceDriver: ModeDriver {
  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .appearance,
      displayName: L10n.text("appearance_mode"),
      summary: L10n.text("appearance_summary"),
      symbol: "circle.lefthalf.filled",
      stateATitle: L10n.text("light_mode"),
      stateBTitle: L10n.text("dark_mode"),
      permissionNote: L10n.text("appearance_note")
    )
  }

  func readState() throws -> ToggleState {
    let result = try executeAppleScript(
      "tell application \"System Events\" to tell appearance preferences to get dark mode"
    )
    return result.booleanValue ? .b : .a
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    let value = target == .b ? "true" : "false"
    _ = try executeAppleScript(
      "tell application \"System Events\" to tell appearance preferences to set dark mode to \(value)"
    )
    return try readState()
  }

  private func executeAppleScript(
    _ source: String
  ) throws -> NSAppleEventDescriptor {
    var result: Result<NSAppleEventDescriptor, Error>!
    let work = {
      guard let script = NSAppleScript(source: source) else {
        result = .failure(
          CapswitchError.appearanceAutomationFailed("スクリプトを作成できません。")
        )
        return
      }
      var errorInfo: NSDictionary?
      let descriptor = script.executeAndReturnError(&errorInfo)
      if let errorInfo {
        let message =
          errorInfo[NSAppleScript.errorMessage] as? String
          ?? errorInfo.description
        result = .failure(
          CapswitchError.appearanceAutomationFailed(message)
        )
      } else {
        result = .success(descriptor)
      }
    }

    if Thread.isMainThread {
      work()
    } else {
      DispatchQueue.main.sync(execute: work)
    }
    return try result.get()
  }
}
