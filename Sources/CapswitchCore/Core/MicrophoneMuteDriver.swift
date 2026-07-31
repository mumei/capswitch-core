import CoreAudio
import Foundation

struct MicrophoneMuteDriver: ModeDriver {
  private let deviceService: AudioInputDeviceService

  init(deviceService: AudioInputDeviceService) {
    self.deviceService = deviceService
  }

  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .microphone,
      displayName: L10n.text("mic_mode"),
      summary: L10n.text("mic_summary"),
      symbol: "mic.slash",
      stateATitle: L10n.text("mic_on"),
      stateBTitle: L10n.text("muted"),
      permissionNote: L10n.text("mic_note")
    )
  }

  func readState() throws -> ToggleState {
    let device = try deviceService.selectedDevice()
    return try deviceService.isMuted(device) ? .b : .a
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    let device = try deviceService.selectedDevice()
    try deviceService.setMuted(target == .b, on: device)
    return try readState()
  }

}
