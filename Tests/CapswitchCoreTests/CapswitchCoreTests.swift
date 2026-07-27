import XCTest
@testable import CapswitchCore

final class CapswitchCoreTests: XCTestCase {
  func testThreeTapShortcutDefersUntilThirdTap() {
    var recognizer = CapsLockTapSequenceRecognizer(shortcut: .threeTaps)

    XCTAssertEqual(recognizer.registerTap(at: 0), .pending(sequenceID: 1))
    XCTAssertEqual(recognizer.registerTap(at: 100_000_000), .pending(sequenceID: 2))
    XCTAssertEqual(recognizer.registerTap(at: 200_000_000), .action(.nativeCapsLockToggle))
  }

  func testSingleTapModePressIsImmediateWhenNativeShortcutIsDisabled() {
    var recognizer = CapsLockTapSequenceRecognizer(shortcut: .disabled)

    XCTAssertEqual(recognizer.registerTap(at: 0), .action(.modePress(count: 1)))
  }
}
