import SwiftUI

enum SortPlayback {
  enum Profile {
    case bubble
    case insertion
    case selection
    case merge
  }

  static func finish(
    count: Int,
    activeIndices: Binding<Set<Int>>,
    sortedIndices: Binding<Set<Int>>,
    isRunning: Binding<Bool>,
    timeScale: Binding<Double>
  ) async {
    activeIndices.wrappedValue = []
    sortedIndices.wrappedValue = []

    let initialPause = AlgorithmPlayback.scaledNanoseconds(
      90_000_000,
      by: timeScale.wrappedValue
    )
    guard await AlgorithmPlayback.wait(nanoseconds: initialPause) else { return }

    let baseWaveDelay: UInt64 = count <= 16 ? 55_000_000 : 24_000_000
    for index in 0..<count {
      withAnimation(.easeOut(duration: 0.16)) {
        sortedIndices.wrappedValue.insert(index)
      }
      let waveDelay = AlgorithmPlayback.scaledNanoseconds(
        baseWaveDelay,
        by: timeScale.wrappedValue
      )
      guard await AlgorithmPlayback.wait(nanoseconds: waveDelay) else { return }
    }

    isRunning.wrappedValue = false
  }

  static func waitForStep(
    count: Int,
    profile: Profile,
    timeScale: Double
  ) async -> Bool {
    let delays: (small: UInt64, medium: UInt64, large: UInt64)
    switch profile {
    case .bubble, .selection:
      delays = (140_000_000, 65_000_000, 25_000_000)
    case .insertion:
      delays = (150_000_000, 70_000_000, 28_000_000)
    case .merge:
      delays = (170_000_000, 80_000_000, 35_000_000)
    }

    let delay =
      count <= 8
      ? delays.small
      : (count <= 16 ? delays.medium : delays.large)
    return await AlgorithmPlayback.wait(
      nanoseconds: AlgorithmPlayback.scaledNanoseconds(delay, by: timeScale)
    )
  }
}
