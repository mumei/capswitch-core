import CapswitchHID
import Foundation

actor LEDController {
  func devices() -> [KeyboardDevice] {
    let count = max(0, Int(capswitch_led_device_count()))
    return (0..<count).compactMap { index in
      var registryID: UInt64 = 0
      var buffer = [CChar](repeating: 0, count: 256)
      let result = capswitch_led_device_at(
        Int32(index),
        &registryID,
        &buffer,
        buffer.count
      )
      guard result == CAPSWITCH_OK else { return nil }
      return KeyboardDevice(
        id: registryID,
        name: String(cString: buffer)
      )
    }
  }

  func read(deviceID: UInt64) throws -> Bool {
    var value: Int32 = 0
    let result = capswitch_led_read(deviceID, &value)
    guard result == CAPSWITCH_OK else {
      if result == CAPSWITCH_NOT_FOUND {
        throw CapswitchError.ledDeviceUnavailable
      }
      throw CapswitchError.ledReadFailed(result)
    }
    return value != 0
  }

  @discardableResult
  func set(_ isOn: Bool, deviceID: UInt64) throws -> Bool {
    let result = capswitch_led_write(deviceID, isOn ? 1 : 0)
    guard result == CAPSWITCH_OK else {
      if result == CAPSWITCH_NOT_FOUND {
        throw CapswitchError.ledDeviceUnavailable
      }
      throw CapswitchError.ledWriteFailed(result)
    }
    return try read(deviceID: deviceID) == isOn
  }

  func blink(
    count: Int,
    interval: Duration,
    deviceID: UInt64
  ) async throws {
    let original = try read(deviceID: deviceID)
    defer {
      _ = try? set(original, deviceID: deviceID)
    }

    // 実機検証で「ONへ初期化してから点滅」が安定したため順序を固定する。
    _ = try set(true, deviceID: deviceID)
    try await Task.sleep(for: .milliseconds(140))

    for _ in 0..<max(1, count) {
      _ = try set(false, deviceID: deviceID)
      try await Task.sleep(for: interval)
      _ = try set(true, deviceID: deviceID)
      try await Task.sleep(for: interval)
    }
  }
}
