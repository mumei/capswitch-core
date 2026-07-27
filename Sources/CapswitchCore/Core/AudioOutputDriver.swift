import Foundation

struct AudioOutputDriver: ModeDriver {
  let service: AudioOutputDeviceService

  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .audioOutput,
      displayName: L10n.text("audio_output_mode"),
      summary: L10n.text("audio_output_summary"),
      symbol: "hifispeaker.2.fill",
      stateATitle: L10n.text("output_previous"),
      stateBTitle: L10n.text("output_next"),
      permissionNote: L10n.text("audio_output_note")
    )
  }

  func readState() throws -> ToggleState {
    let devices = service.devices()
    let current = try service.defaultDevice()
    let index = devices.firstIndex(where: { $0.id == current }) ?? 0
    return index.isMultiple(of: 2) ? .a : .b
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    try advance(by: 1)
    return try readState()
  }

  func perform(count: Int) throws -> (ToggleState, ToggleState) {
    let previous = try readState()
    try advance(by: max(1, count))
    return (previous, try readState())
  }

  func presentation(for state: ToggleState) throws -> ModePresentation {
    let devices = service.devices()
    let current = try service.defaultDevice()
    let index = devices.firstIndex(where: { $0.id == current }) ?? 0
    let name =
      devices.first(where: { $0.id == current })?.name
      ?? L10n.text("unknown_output")
    return ModePresentation(
      title: name,
      symbol: "hifispeaker.fill",
      ledIsOn: true,
      signalCount: SelectionLEDPattern.pulseCount(for: index)
    )
  }

  private func advance(by count: Int) throws {
    let devices = service.devices()
    guard !devices.isEmpty else {
      throw CapswitchError.modeUnavailable(descriptor.displayName)
    }
    let current = try service.defaultDevice()
    let index = devices.firstIndex(where: { $0.id == current }) ?? 0
    try service.select(devices[(index + count) % devices.count].id)
  }
}
