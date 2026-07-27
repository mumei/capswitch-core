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

  init(selectedDeviceID: AudioDeviceID = kAudioObjectUnknown) {
    self.selectedDeviceID = selectedDeviceID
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
    var address = Self.muteAddress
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

  static var muteAddress: AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(
      mSelector: kAudioDevicePropertyMute,
      mScope: kAudioDevicePropertyScopeInput,
      mElement: kAudioObjectPropertyElementMain
    )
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
}
