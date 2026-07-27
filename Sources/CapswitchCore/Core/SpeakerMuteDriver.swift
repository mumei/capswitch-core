import Foundation

struct SpeakerMuteDriver: ModeDriver {
  let service: AudioOutputDeviceService

  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .speakerMute,
      displayName: L10n.text("speaker_mute_mode"),
      summary: L10n.text("speaker_mute_summary"),
      symbol: "speaker.slash.fill",
      stateATitle: L10n.text("sound_on"),
      stateBTitle: L10n.text("speaker_muted"),
      permissionNote: L10n.text("speaker_mute_note")
    )
  }

  func readState() throws -> ToggleState {
    try service.isMuted() ? .b : .a
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    try service.setMuted(target == .b)
    return try readState()
  }
}
