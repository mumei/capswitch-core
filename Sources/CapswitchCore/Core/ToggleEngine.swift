import Foundation

actor ToggleEngine {
  private var driver: any ModeDriver
  private var isProcessing = false
  private var hasPendingRequest = false

  init(driver: any ModeDriver) {
    self.driver = driver
  }

  func currentState() throws -> ToggleState {
    try driver.readState()
  }

  func select(driver candidate: any ModeDriver) throws -> ToggleState {
    let state = try candidate.readState()
    driver = candidate
    hasPendingRequest = false
    return state
  }

  func toggle(
    count: Int = 1,
    feedback:
      @escaping @Sendable (
        ModePresentation,
        ToggleState
      ) async -> Bool
  ) async throws -> [ToggleResult] {
    if isProcessing {
      hasPendingRequest = true
      return []
    }

    isProcessing = true
    defer { isProcessing = false }

    var results: [ToggleResult] = []
    repeat {
      hasPendingRequest = false
      let (previous, current) = try driver.perform(count: count)
      let presentation = try driver.presentation(for: current)
      let ledSynchronized = await feedback(presentation, current)
      results.append(
        ToggleResult(
          previous: previous,
          current: current,
          changedAt: Date(),
          ledSynchronized: ledSynchronized,
          presentation: presentation
        )
      )
    } while hasPendingRequest
    return results
  }

  func reverse(
    count: Int = 1,
    feedback:
      @escaping @Sendable (
        ModePresentation,
        ToggleState
      ) async -> Bool
  ) async throws -> ToggleResult {
    let (previous, current) = try driver.performReverse(count: count)
    let presentation = try driver.presentation(for: current)
    let ledSynchronized = await feedback(presentation, current)
    return ToggleResult(
      previous: previous,
      current: current,
      changedAt: Date(),
      ledSynchronized: ledSynchronized,
      presentation: presentation
    )
  }

  func presentation() throws -> (ToggleState, ModePresentation) {
    let state = try driver.readState()
    return (state, try driver.presentation(for: state))
  }
}
