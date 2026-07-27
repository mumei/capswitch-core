import Foundation

final class ModeRegistry: @unchecked Sendable {
  private let drivers: [ModeID: any ModeDriver]

  init(
    drivers: [any ModeDriver]? = nil,
    audioInputService: AudioInputDeviceService = AudioInputDeviceService(),
    shortcutService: ShortcutService = ShortcutService()
  ) {
    let outputService = AudioOutputDeviceService.shared
    let microphone = MicrophoneMuteDriver(
      deviceService: audioInputService
    )
    let awake = AwakeDriver()
    let resolvedDrivers: [any ModeDriver] =
      drivers ?? [
        FnMediaDriver(),
        microphone,
        SpeakerMuteDriver(service: outputService),
        VolumeDriver(service: outputService),
        AudioOutputDriver(service: outputService),
        InputSourceDriver(service: InputSourceService()),
        PomodoroDriver(),
        ShortcutModeDriver(service: shortcutService),
        AppearanceDriver(),
        awake,
      ]
    self.drivers = Dictionary(
      uniqueKeysWithValues: resolvedDrivers.map { ($0.descriptor.id, $0) }
    )
  }

  var descriptors: [ModeDescriptor] {
    ModeID.allCases.compactMap { drivers[$0]?.descriptor }
  }

  func driver(for id: ModeID) -> any ModeDriver {
    drivers[id] ?? drivers[.fnMedia]!
  }

  func descriptor(for id: ModeID) -> ModeDescriptor {
    driver(for: id).descriptor
  }
}
