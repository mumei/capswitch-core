import CoreAudio
import Foundation

struct AudioInputDevice: Identifiable, Hashable, Sendable {
  let id: AudioDeviceID
  let name: String
  let isDefault: Bool
  let supportsMute: Bool
}

final class AudioInputDeviceService: @unchecked Sendable {
  private let lock = NSLock()
  private var selectedDeviceID: AudioDeviceID
  private let defaults: UserDefaults

  init(
    selectedDeviceID: AudioDeviceID = kAudioObjectUnknown,
    defaults: UserDefaults = .standard
  ) {
    self.selectedDeviceID = selectedDeviceID
    self.defaults = defaults
  }

  func setSelectedDeviceID(_ id: AudioDeviceID) {
    lock.lock()
    selectedDeviceID = id
    lock.unlock()
  }

  func selectedID() -> AudioDeviceID {
    lock.lock()
    defer { lock.unlock() }
    return selectedDeviceID
  }

  func devices() -> [AudioInputDevice] {
    let defaultID = defaultInputDeviceID()
    return allDeviceIDs()
      .filter(hasInputStreams)
      .map { id in
        AudioInputDevice(
          id: id,
          name: deviceName(id) ?? "入力デバイス \(id)",
          isDefault: id == defaultID,
          supportsMute: supportsMute(id)
        )
      }
      .sorted {
        if $0.isDefault != $1.isDefault {
          return $0.isDefault
        }
        return $0.name.localizedStandardCompare($1.name) == .orderedAscending
      }
  }

  func selectedDevice() throws -> AudioDeviceID {
    let id = selectedID()
    guard id != kAudioObjectUnknown,
      devices().contains(where: { $0.id == id })
    else {
      throw CapswitchError.microphoneDeviceNotSelected
    }
    return id
  }

  func supportsMute(_ device: AudioDeviceID) -> Bool {
    !controlAddresses(
      selector: kAudioDevicePropertyMute,
      device: device
    ).isEmpty
      || !controlAddresses(
        selector: kAudioDevicePropertyVolumeScalar,
        device: device
      ).isEmpty
  }

  func isMuted(_ device: AudioDeviceID) throws -> Bool {
    let muteAddresses = controlAddresses(
      selector: kAudioDevicePropertyMute,
      device: device
    )
    if !muteAddresses.isEmpty {
      return try muteAddresses.allSatisfy {
        try readUInt32(device: device, address: $0) != 0
      }
    }

    let volumeAddresses = controlAddresses(
      selector: kAudioDevicePropertyVolumeScalar,
      device: device
    )
    guard !volumeAddresses.isEmpty else {
      throw CapswitchError.microphoneMuteUnsupported
    }
    return try volumeAddresses.allSatisfy {
      try readFloat32(device: device, address: $0) <= 0.001
    }
  }

  func setMuted(
    _ muted: Bool,
    on device: AudioDeviceID
  ) throws {
    let muteAddresses = controlAddresses(
      selector: kAudioDevicePropertyMute,
      device: device
    )
    if !muteAddresses.isEmpty {
      for address in muteAddresses {
        try writeUInt32(
          muted ? 1 : 0,
          device: device,
          address: address
        )
      }
      return
    }

    let volumeAddresses = controlAddresses(
      selector: kAudioDevicePropertyVolumeScalar,
      device: device
    )
    guard !volumeAddresses.isEmpty else {
      throw CapswitchError.microphoneMuteUnsupported
    }

    let key = "microphonePreviousVolume.\(device)"
    if muted {
      let currentVolumes = try volumeAddresses.map {
        try readFloat32(device: device, address: $0)
      }
      if let previous = currentVolumes.max(), previous > 0.001 {
        defaults.set(Double(previous), forKey: key)
      }
      for address in volumeAddresses {
        try writeFloat32(0, device: device, address: address)
      }
    } else {
      let stored = defaults.object(forKey: key) as? Double
      let restored = Float32(
        min(1, max(0.01, stored ?? 1))
      )
      for address in volumeAddresses {
        try writeFloat32(
          restored,
          device: device,
          address: address
        )
      }
    }
  }

  static func preferredAutomaticDevice(
    from devices: [AudioInputDevice]
  ) -> AudioInputDevice? {
    devices.first { $0.isDefault && $0.supportsMute }
      ?? devices.first { $0.supportsMute }
      ?? devices.first { $0.isDefault }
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
    let count = Int(size) / MemoryLayout<AudioDeviceID>.size
    var ids = Array(
      repeating: AudioDeviceID(kAudioObjectUnknown),
      count: count
    )
    guard
      AudioObjectGetPropertyData(
        AudioObjectID(kAudioObjectSystemObject),
        &address,
        0,
        nil,
        &size,
        &ids
      ) == noErr
    else {
      return []
    }
    return ids
  }

  private func hasInputStreams(_ device: AudioDeviceID) -> Bool {
    var address = AudioObjectPropertyAddress(
      mSelector: kAudioDevicePropertyStreams,
      mScope: kAudioDevicePropertyScopeInput,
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

  private func defaultInputDeviceID() -> AudioDeviceID {
    var address = AudioObjectPropertyAddress(
      mSelector: kAudioHardwarePropertyDefaultInputDevice,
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

  private func controlAddresses(
    selector: AudioObjectPropertySelector,
    device: AudioDeviceID
  ) -> [AudioObjectPropertyAddress] {
    let main = address(
      selector: selector,
      element: kAudioObjectPropertyElementMain
    )
    if isSettable(main, device: device) {
      return [main]
    }

    return (1...32).compactMap { element in
      let candidate = address(
        selector: selector,
        element: AudioObjectPropertyElement(element)
      )
      return isSettable(candidate, device: device)
        ? candidate
        : nil
    }
  }

  private func address(
    selector: AudioObjectPropertySelector,
    element: AudioObjectPropertyElement
  ) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(
      mSelector: selector,
      mScope: kAudioDevicePropertyScopeInput,
      mElement: element
    )
  }

  private func isSettable(
    _ address: AudioObjectPropertyAddress,
    device: AudioDeviceID
  ) -> Bool {
    var address = address
    guard AudioObjectHasProperty(device, &address) else {
      return false
    }
    var settable = DarwinBoolean(false)
    return AudioObjectIsPropertySettable(
      device,
      &address,
      &settable
    ) == noErr && settable.boolValue
  }

  private func readUInt32(
    device: AudioDeviceID,
    address: AudioObjectPropertyAddress
  ) throws -> UInt32 {
    var address = address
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
    return value
  }

  private func readFloat32(
    device: AudioDeviceID,
    address: AudioObjectPropertyAddress
  ) throws -> Float32 {
    var address = address
    var value: Float32 = 0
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
    return value
  }

  private func writeUInt32(
    _ value: UInt32,
    device: AudioDeviceID,
    address: AudioObjectPropertyAddress
  ) throws {
    var address = address
    var value = value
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

  private func writeFloat32(
    _ value: Float32,
    device: AudioDeviceID,
    address: AudioObjectPropertyAddress
  ) throws {
    var address = address
    var value = value
    let status = AudioObjectSetPropertyData(
      device,
      &address,
      0,
      nil,
      UInt32(MemoryLayout<Float32>.size),
      &value
    )
    guard status == noErr else {
      throw CapswitchError.audioOperationFailed(status)
    }
  }
}
