import XCTest
@testable import CapswitchCore

final class InputMonitorTests: XCTestCase {
  func testPermissionIsInvalidatedWhenEventTapRejectsAccess() {
    let reported = InputPermissionStatus(accessibilityGranted: true)

    XCTAssertFalse(
      reported.invalidatedByMonitor(true).accessibilityGranted
    )
    XCTAssertTrue(
      reported.invalidatedByMonitor(false).accessibilityGranted
    )
  }

  func testPermissionRemovalRequiresRestartOnlyForStaleGrantedState() {
    let granted = InputPermissionStatus(accessibilityGranted: true)
    let rejected = InputPermissionStatus(accessibilityGranted: false)

    XCTAssertTrue(
      InputPermissionStatus.requiresRestartAfterPermissionRemoval(
        reportedStatus: granted,
        effectiveStatus: rejected
      )
    )
    XCTAssertFalse(
      InputPermissionStatus.requiresRestartAfterPermissionRemoval(
        reportedStatus: rejected,
        effectiveStatus: rejected
      )
    )
  }

  func testAccessibilityRequestUsesEffectivePermissionStatus() {
    let granted = InputPermissionStatus(accessibilityGranted: true)
    let rejected = InputPermissionStatus(accessibilityGranted: false)

    XCTAssertTrue(
      InputMonitor.shouldRequestAccessibilityPermission(
        reportedStatus: granted,
        effectiveStatus: rejected
      )
    )
    XCTAssertFalse(
      InputMonitor.shouldRequestAccessibilityPermission(
        reportedStatus: granted,
        effectiveStatus: granted
      )
    )
  }

  func testNativeCapsLockToggleWritesAndVerifiesState() {
    var state = false
    var writes: [Bool] = []
    let monitor = InputMonitor(
      nativeCapsLockStateReader: { state },
      nativeCapsLockStateWriter: { enabled in
        writes.append(enabled)
        state = enabled
        return true
      },
      handler: { _ in }
    )

    XCTAssertEqual(monitor.postNativeCapsLockToggle(), true)
    XCTAssertEqual(writes, [true])
    XCTAssertTrue(monitor.nativeCapsLockIsEnabled)

    XCTAssertEqual(monitor.postNativeCapsLockToggle(), false)
    XCTAssertEqual(writes, [true, false])
    XCTAssertFalse(monitor.nativeCapsLockIsEnabled)
  }

  func testNativeCapsLockWriteFailsWhenStateDoesNotChange() {
    let monitor = InputMonitor(
      nativeCapsLockStateReader: { false },
      nativeCapsLockStateWriter: { _ in true },
      handler: { _ in }
    )

    XCTAssertFalse(monitor.postNativeCapsLock(enabled: true))
  }

  func testRemapperParsesHIDUtilOutput() throws {
    let output = """
      (
        {
          HIDKeyboardModifierMappingDst = 30064771181;
          HIDKeyboardModifierMappingSrc = 30064771129;
        }
      )
      """

    XCTAssertEqual(
      try CapsLockRemapper.parseMappings(output),
      [[
        CapsLockRemapper.sourceKey: CapsLockRemapper.capsLockUsage,
        CapsLockRemapper.destinationKey: CapsLockRemapper.f18Usage,
      ]]
    )
  }

  func testRemapperPreservesNonCapsLockMappings() {
    let otherSource: UInt64 = 0x7_0000_00E0
    let mappings: [CapsLockRemapper.Mapping] = [
      [
        CapsLockRemapper.sourceKey: otherSource,
        CapsLockRemapper.destinationKey: 0x7_0000_00E3,
      ],
      [
        CapsLockRemapper.sourceKey: CapsLockRemapper.capsLockUsage,
        CapsLockRemapper.destinationKey: 0x7_0000_00E0,
      ],
    ]

    let replaced = CapsLockRemapper.replacingCapsLockMapping(in: mappings)

    XCTAssertEqual(replaced[0], mappings[0])
    XCTAssertEqual(
      replaced[1],
      [
        CapsLockRemapper.sourceKey: CapsLockRemapper.capsLockUsage,
        CapsLockRemapper.destinationKey: CapsLockRemapper.f18Usage,
      ]
    )
  }

  func testRemapperRestoresOriginalCapsLockMappingWithoutChangingOthers() {
    let otherMapping: CapsLockRemapper.Mapping = [
      CapsLockRemapper.sourceKey: 0x7_0000_00E0,
      CapsLockRemapper.destinationKey: 0x7_0000_00E3,
    ]
    let originalCapsMapping: CapsLockRemapper.Mapping = [
      CapsLockRemapper.sourceKey: CapsLockRemapper.capsLockUsage,
      CapsLockRemapper.destinationKey: 0x7_0000_00E0,
    ]
    let active = [
      otherMapping,
      [
        CapsLockRemapper.sourceKey: CapsLockRemapper.capsLockUsage,
        CapsLockRemapper.destinationKey: CapsLockRemapper.f18Usage,
      ],
    ]

    XCTAssertEqual(
      CapsLockRemapper.restoringCapsLockMappings(
        in: active,
        originalCapsLockMappings: [originalCapsMapping]
      ),
      [otherMapping, originalCapsMapping]
    )
  }

  func testRemapperRemovesStaleCapswitchMappingWhenNoBackupExists() {
    let stale: [CapsLockRemapper.Mapping] = [
      [
        CapsLockRemapper.sourceKey: CapsLockRemapper.capsLockUsage,
        CapsLockRemapper.destinationKey: CapsLockRemapper.f18Usage,
      ]
    ]

    XCTAssertTrue(
      CapsLockRemapper.originalCapsLockMappings(in: stale).isEmpty
    )
    XCTAssertTrue(
      CapsLockRemapper.restoringCapsLockMappings(
        in: stale,
        originalCapsLockMappings: []
      ).isEmpty
    )
  }

  func testRemapperPreservesCustomOriginalCapsLockMapping() {
    let custom: CapsLockRemapper.Mapping = [
      CapsLockRemapper.sourceKey: CapsLockRemapper.capsLockUsage,
      CapsLockRemapper.destinationKey: 0x7_0000_00E0,
    ]

    XCTAssertEqual(
      CapsLockRemapper.originalCapsLockMappings(in: [custom]),
      [custom]
    )
  }

  func testAutomaticMicrophonePrefersControllableDefaultDevice() {
    let devices = [
      AudioInputDevice(
        id: 1,
        name: "Other",
        isDefault: false,
        supportsMute: true
      ),
      AudioInputDevice(
        id: 2,
        name: "Default",
        isDefault: true,
        supportsMute: true
      ),
    ]

    XCTAssertEqual(
      AudioInputDeviceService.preferredAutomaticDevice(from: devices)?.id,
      2
    )
  }
}
