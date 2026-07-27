import CoreAudio
import Foundation

struct AudioOutputDevice: Identifiable, Hashable, Sendable {
  let id: AudioDeviceID
  let name: String
  let isDefault: Bool
}

final class AudioOutputDeviceService: @unchecked Sendable {
  static let shared = AudioOutputDeviceService()

  func devices() -> [AudioOutputDevice] {
    let defaultID = defaultDeviceID()
    let discoveredDevices =
      allDeviceIDs()
      .filter(hasOutputStreams)
      .map {
        AudioOutputDevice(
          id: $0,
          name: deviceName($0)
            ?? L10n.text("output_device_fallback", Int($0)),
          isDefault: $0 == defaultID
        )
      }
    return Self.selectableDevices(
      discoveredDevices,
      canBeDefault: canBeDefaultOutput
    )
  }

  static func selectableDevices(
    _ devices: [AudioOutputDevice],
    canBeDefault: (AudioDeviceID) -> Bool
  ) -> [AudioOutputDevice] {
    stableOrder(devices.filter { canBeDefault($0.id) })
  }

  static func stableOrder(
    _ devices: [AudioOutputDevice]
  ) -> [AudioOutputDevice] {
    devices.sorted {
      let nameOrder = $0.name.localizedStandardCompare($1.name)
      if nameOrder != .orderedSame {
        return nameOrder == .orderedAscending
      }
      return $0.id < $1.id
    }
  }

  func defaultDevice() throws -> AudioDeviceID {
    let id = defaultDeviceID()
    guard id != kAudioObjectUnknown else {
      throw CapswitchError.modeUnavailable(
        L10n.text("audio_output_mode")
      )
    }
    return id
  }

  func select(_ device: AudioDeviceID) throws {
    guard canBeDefaultOutput(device) else {
      throw CapswitchError.modeUnavailable(
        L10n.text("audio_output_mode")
      )
    }

    try setDefaultDevice(
      device,
      selector: kAudioHardwarePropertyDefaultOutputDevice
    )

    if canBeDefaultSystemOutput(device) {
      try setDefaultDevice(
        device,
        selector: kAudioHardwarePropertyDefaultSystemOutputDevice
      )
    }

    guard defaultDeviceID() == device else {
      throw CapswitchError.modeUnavailable(
        L10n.text("audio_output_mode")
      )
    }
  }

  private func setDefaultDevice(
    _ device: AudioDeviceID,
    selector: AudioObjectPropertySelector
  ) throws {
    var value = device
    var address = AudioObjectPropertyAddress(
      mSelector: selector,
      mScope: kAudioObjectPropertyScopeGlobal,
      mElement: kAudioObjectPropertyElementMain
    )
    let status = AudioObjectSetPropertyData(
      AudioObjectID(kAudioObjectSystemObject),
      &address,
      0,
      nil,
      UInt32(MemoryLayout<AudioDeviceID>.size),
      &value
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
  }

  func isMuted() throws -> Bool {
    let device = try defaultDevice()
    var address = muteAddress
    guard AudioObjectHasProperty(device, &address) else {
      return try volume() <= 0.001
    }
    var value: UInt32 = 0
    var size = UInt32(MemoryLayout<UInt32>.size)
    let status = AudioObjectGetPropertyData(
      device,
      &address,
      0,
      nil,
      &size,
      &value
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
    return value != 0
  }

  func setMuted(_ muted: Bool) throws {
    let device = try defaultDevice()
    var address = muteAddress
    guard AudioObjectHasProperty(device, &address) else {
      let current = try volume()
      try setVolumeRaw(
        muted ? 0 : (current <= 0.001 ? 0.5 : current),
        device: device
      )
      return
    }
    var value: UInt32 = muted ? 1 : 0
    let status = AudioObjectSetPropertyData(
      device,
      &address,
      0,
      nil,
      UInt32(MemoryLayout<UInt32>.size),
      &value
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
  }

  func volume() throws -> Double {
    let device = try defaultDevice()
    var address = volumeAddress(for: device)
    var value = Float32(0)
    var size = UInt32(MemoryLayout<Float32>.size)
    let status = AudioObjectGetPropertyData(
      device,
      &address,
      0,
      nil,
      &size,
      &value
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
    return min(max(Double(value), 0), 1)
  }

  func setVolume(_ value: Double) throws {
    let device = try defaultDevice()
    try setVolumeRaw(value, device: device)
    if value > 0 {
      var address = muteAddress
      if AudioObjectHasProperty(device, &address) {
        var muted: UInt32 = 0
        _ = AudioObjectSetPropertyData(
          device,
          &address,
          0,
          nil,
          UInt32(MemoryLayout<UInt32>.size),
          &muted
        )
      }
    }
  }

  private func setVolumeRaw(
    _ value: Double,
    device: AudioDeviceID
  ) throws {
    var address = volumeAddress(for: device)
    var scalar = Float32(min(max(value, 0), 1))
    let status = AudioObjectSetPropertyData(
      device,
      &address,
      0,
      nil,
      UInt32(MemoryLayout<Float32>.size),
      &scalar
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
  }

  private var muteAddress: AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(
      mSelector: kAudioDevicePropertyMute,
      mScope: kAudioDevicePropertyScopeOutput,
      mElement: kAudioObjectPropertyElementMain
    )
  }

  private func volumeAddress(
    for device: AudioDeviceID
  ) -> AudioObjectPropertyAddress {
    var virtual = AudioObjectPropertyAddress(
      mSelector: AudioObjectPropertySelector(0x766D_7663),
      mScope: kAudioDevicePropertyScopeOutput,
      mElement: kAudioObjectPropertyElementMain
    )
    if AudioObjectHasProperty(device, &virtual) {
      return virtual
    }
    return AudioObjectPropertyAddress(
      mSelector: kAudioDevicePropertyVolumeScalar,
      mScope: kAudioDevicePropertyScopeOutput,
      mElement: kAudioObjectPropertyElementMain
    )
  }

  private func defaultDeviceID() -> AudioDeviceID {
    var address = AudioObjectPropertyAddress(
      mSelector: kAudioHardwarePropertyDefaultOutputDevice,
      mScope: kAudioObjectPropertyScopeGlobal,
      mElement: kAudioObjectPropertyElementMain
    )
    var device = AudioDeviceID(kAudioObjectUnknown)
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    guard
      AudioObjectGetPropertyData(
        AudioObjectID(kAudioObjectSystemObject),
        &address,
        0,
        nil,
        &size,
        &device
      ) == noErr
    else {
      return kAudioObjectUnknown
    }
    return device
  }

  private func allDeviceIDs() -> [AudioDeviceID] {
    var address = AudioObjectPropertyAddress(
      mSelector: kAudioHardwarePropertyDevices,
      mScope: kAudioObjectPropertyScopeGlobal,
      mElement: kAudioObjectPropertyElementMain
    )
    var size: UInt32 = 0
    guard
      AudioObjectGetPropertyDataSize(
        AudioObjectID(kAudioObjectSystemObject),
        &address,
        0,
        nil,
        &size
      ) == noErr
    else {
      return []
    }
    var devices = Array(
      repeating: AudioDeviceID(kAudioObjectUnknown),
      count: Int(size) / MemoryLayout<AudioDeviceID>.size
    )
    guard
      AudioObjectGetPropertyData(
        AudioObjectID(kAudioObjectSystemObject),
        &address,
        0,
        nil,
        &size,
        &devices
      ) == noErr
    else {
      return []
    }
    return devices
  }

  private func hasOutputStreams(_ device: AudioDeviceID) -> Bool {
    var address = AudioObjectPropertyAddress(
      mSelector: kAudioDevicePropertyStreams,
      mScope: kAudioDevicePropertyScopeOutput,
      mElement: kAudioObjectPropertyElementMain
    )
    var size: UInt32 = 0
    return AudioObjectGetPropertyDataSize(
      device,
      &address,
      0,
      nil,
      &size
    ) == noErr && size >= UInt32(MemoryLayout<AudioStreamID>.size)
  }

  private func canBeDefaultOutput(_ device: AudioDeviceID) -> Bool {
    uint32Property(
      device,
      selector: kAudioDevicePropertyDeviceCanBeDefaultDevice,
      scope: kAudioDevicePropertyScopeOutput
    ) == 1
  }

  private func canBeDefaultSystemOutput(
    _ device: AudioDeviceID
  ) -> Bool {
    uint32Property(
      device,
      selector: kAudioDevicePropertyDeviceCanBeDefaultSystemDevice,
      scope: kAudioDevicePropertyScopeOutput
    ) == 1
  }

  private func uint32Property(
    _ device: AudioDeviceID,
    selector: AudioObjectPropertySelector,
    scope: AudioObjectPropertyScope
  ) -> UInt32? {
    var address = AudioObjectPropertyAddress(
      mSelector: selector,
      mScope: scope,
      mElement: kAudioObjectPropertyElementMain
    )
    guard AudioObjectHasProperty(device, &address) else {
      return nil
    }
    var value: UInt32 = 0
    var size = UInt32(MemoryLayout<UInt32>.size)
    guard AudioObjectGetPropertyData(
      device,
      &address,
      0,
      nil,
      &size,
      &value
    ) == noErr else {
      return nil
    }
    return value
  }

  private func deviceName(_ device: AudioDeviceID) -> String? {
    var address = AudioObjectPropertyAddress(
      mSelector: kAudioObjectPropertyName,
      mScope: kAudioObjectPropertyScopeGlobal,
      mElement: kAudioObjectPropertyElementMain
    )
    var name: Unmanaged<CFString>?
    var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    guard
      AudioObjectGetPropertyData(
        device,
        &address,
        0,
        nil,
        &size,
        &name
      ) == noErr
    else {
      return nil
    }
    return name?.takeUnretainedValue() as String?
  }
}
