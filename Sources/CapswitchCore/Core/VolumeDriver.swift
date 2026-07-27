import Foundation

struct VolumeDriver: ModeDriver {
  let service: AudioOutputDeviceService

  var descriptor: ModeDescriptor {
    ModeDescriptor(
      id: .volume,
      displayName: L10n.text("volume_mode"),
      summary: L10n.text("volume_summary"),
      symbol: "speaker.wave.2.fill",
      stateATitle: L10n.text("volume_low"),
      stateBTitle: L10n.text("volume_high"),
      permissionNote: L10n.text("volume_note")
    )
  }

  func readState() throws -> ToggleState {
    try service.volume() >= 0.5 ? .b : .a
  }

  func apply(_ target: ToggleState) throws -> ToggleState {
    let current = try service.volume()
    let next = Self.increasedVolume(from: current)
    try service.setVolume(next)
    return try readState()
  }

  func perform(count: Int) throws -> (ToggleState, ToggleState) {
    let previous = try readState()
    var value = try service.volume()
    for _ in 0..<max(1, count) {
      value = Self.increasedVolume(from: value)
    }
    try service.setVolume(value)
    return (previous, try readState())
  }

  func performReverse(count: Int) throws -> (ToggleState, ToggleState) {
    let previous = try readState()
    var value = try service.volume()
    for _ in 0..<max(1, count) {
      value = Self.decreasedVolume(from: value)
    }
    try service.setVolume(value)
    return (previous, try readState())
  }

  func presentation(for state: ToggleState) throws -> ModePresentation {
    let percent = Int((try service.volume() * 100).rounded())
    return ModePresentation(
      title: percent == 0
        ? L10n.text("muted_percent")
        : L10n.text("volume_percent", percent),
      symbol: percent == 0
        ? "speaker.slash.fill"
        : "speaker.wave.2.fill",
      ledIsOn: percent == 100,
      signalCount: nil,
      ledLevel: Double(percent) / 100
    )
  }

  static func increasedVolume(from value: Double) -> Double {
    let percent = max(0, min(100, Int((value * 100).rounded())))
    let nextPercent = min(100, (percent / 5 + 1) * 5)
    return Double(nextPercent) / 100
  }

  static func decreasedVolume(from value: Double) -> Double {
    let percent = max(0, min(100, Int((value * 100).rounded())))
    guard percent > 0 else { return 0 }
    let previousPercent = max(0, ((percent - 1) / 5) * 5)
    return Double(previousPercent) / 100
  }
}
