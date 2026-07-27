import AppKit
import Carbon
import Foundation

enum AutomationPermissionStatus: Equatable, Sendable {
  case authorized
  case notDetermined
  case denied
  case unavailable(Int32)

  var title: String {
    switch self {
    case .authorized:
      return L10n.text("permission_authorized")
    case .notDetermined:
      return L10n.text("permission_not_determined")
    case .denied:
      return L10n.text("not_allowed")
    case .unavailable:
      return L10n.text("permission_unavailable")
    }
  }

  var isAuthorized: Bool {
    self == .authorized
  }
}

struct AutomationPermissionController: Sendable {
  private static let systemEventsBundleID = "com.apple.systemevents"

  func status() async -> AutomationPermissionStatus {
    await determinePermission(askUserIfNeeded: false)
  }

  func request() async -> AutomationPermissionStatus {
    await determinePermission(askUserIfNeeded: true)
  }

  private func determinePermission(
    askUserIfNeeded: Bool
  ) async -> AutomationPermissionStatus {
    guard await ensureSystemEventsIsRunning() else {
      return .unavailable(Int32(procNotFound))
    }
    return await Task.detached {
      Self.determinePermissionSynchronously(
        askUserIfNeeded: askUserIfNeeded
      )
    }.value
  }

  @MainActor
  private func ensureSystemEventsIsRunning() async -> Bool {
    if !NSRunningApplication.runningApplications(
      withBundleIdentifier: Self.systemEventsBundleID
    ).isEmpty {
      return true
    }
    guard
      let url = NSWorkspace.shared.urlForApplication(
        withBundleIdentifier: Self.systemEventsBundleID
      )
    else {
      return false
    }
    return await withCheckedContinuation { continuation in
      NSWorkspace.shared.openApplication(
        at: url,
        configuration: NSWorkspace.OpenConfiguration()
      ) { application, _ in
        continuation.resume(returning: application != nil)
      }
    }
  }

  private static func determinePermissionSynchronously(
    askUserIfNeeded: Bool
  ) -> AutomationPermissionStatus {
    var target = AEAddressDesc()
    let createStatus = systemEventsBundleID.utf8CString.withUnsafeBytes {
      buffer in
      AECreateDesc(
        DescType(typeApplicationBundleID),
        buffer.baseAddress,
        systemEventsBundleID.utf8.count,
        &target
      )
    }
    guard createStatus == noErr else {
      return .unavailable(Int32(createStatus))
    }
    defer { AEDisposeDesc(&target) }

    let result = AEDeterminePermissionToAutomateTarget(
      &target,
      AEEventClass(typeWildCard),
      AEEventID(typeWildCard),
      askUserIfNeeded
    )
    switch result {
    case noErr:
      return .authorized
    case OSStatus(errAEEventWouldRequireUserConsent):
      return .notDetermined
    case OSStatus(errAEEventNotPermitted):
      return .denied
    default:
      return .unavailable(result)
    }
  }
}
