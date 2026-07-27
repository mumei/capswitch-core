import Foundation

protocol ModeDriver: Sendable {
  var descriptor: ModeDescriptor { get }

  func readState() throws -> ToggleState
  func apply(_ target: ToggleState) throws -> ToggleState
  func perform(count: Int) throws -> (ToggleState, ToggleState)
  func performReverse(count: Int) throws -> (ToggleState, ToggleState)
  func presentation(for state: ToggleState) throws -> ModePresentation
}

extension ModeDriver {
  func perform(count: Int) throws -> (ToggleState, ToggleState) {
    let previous = try readState()
    var current = previous
    for _ in 0..<max(1, count) {
      current = try apply(current.next)
    }
    return (previous, current)
  }

  func performReverse(count: Int) throws -> (ToggleState, ToggleState) {
    try perform(count: count)
  }

  func presentation(for state: ToggleState) throws -> ModePresentation {
    ModePresentation(
      title: descriptor.hudTitle(for: state),
      symbol: descriptor.hudSymbol(for: state),
      ledIsOn: state == .b,
      signalCount: nil
    )
  }
}
