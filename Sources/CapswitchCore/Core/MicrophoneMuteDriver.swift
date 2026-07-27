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
    var address = AudioInputDeviceService.muteAddress
    guard AudioObjectHasProperty(device, &address) else {
      throw CapswitchError.microphoneMuteUnsupported
    }

    var muted: UInt32 = 0
    var size = UInt32(MemoryLayout<UInt32>.size)
    let status = AudioObjectGetPropertyData(
      device,
      &address,
      0,
      nil,
      &size,
      &muted
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
    return muted == 0 ? .a : .b
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    let device = try deviceService.selectedDevice()
    var address = AudioInputDeviceService.muteAddress
    guard AudioObjectHasProperty(device, &address) else {
      throw CapswitchError.microphoneMuteUnsupported
    }

    var settable = DarwinBoolean(false)
    let settableStatus = AudioObjectIsPropertySettable(
      device,
      &address,
      &settable
    )
    guard settableStatus == noErr, settable.boolValue else {
      throw CapswitchError.microphoneMuteUnsupported
    }

    var muted: UInt32 = target == .b ? 1 : 0
    let status = AudioObjectSetPropertyData(
      device,
      &address,
      0,
      nil,
      UInt32(MemoryLayout<UInt32>.size),
      &muted
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
    return try readState()
  }

}
