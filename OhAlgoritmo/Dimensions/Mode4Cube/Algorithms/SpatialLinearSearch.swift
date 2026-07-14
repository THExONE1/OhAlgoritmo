import SwiftUI

struct SpatialLinearSearch {
  var checkingCoordinates: Binding<Set<Coordinate3D>>
  var selectedCoordinate: Binding<Coordinate3D?>
  var sideLength: Binding<Int>
  var isRunning: Binding<Bool>
  var timeScale: Binding<Double>

  func search() async {
    let length = sideLength.wrappedValue
    let totalPoints = length * length * length

    for linearIndex in 0..<totalPoints {
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }
      let actual = Coordinate3D(
        linearIndex: linearIndex,
        sideLength: length
      )
      checkingCoordinates.wrappedValue = [actual]
      guard await waitForStep(totalPoints: totalPoints) else { return }
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

      if actual == selectedCoordinate.wrappedValue {
        isRunning.wrappedValue = false
        checkingCoordinates.wrappedValue = [actual]
        await SpatialCrossAnimation.animate(
          checkingCoordinates: checkingCoordinates,
          from: actual,
          sideLength: length
        )
        return
      }
      checkingCoordinates.wrappedValue.remove(actual)
    }

    checkingCoordinates.wrappedValue = []
    isRunning.wrappedValue = false
  }

  private func waitForStep(totalPoints: Int) async -> Bool {
    let delay: UInt64
    if totalPoints <= 27 {
      delay = 240_000_000
    } else if totalPoints <= 64 {
      delay = 150_000_000
    } else if totalPoints <= 216 {
      delay = 70_000_000
    } else {
      delay = 32_000_000
    }
    return await AlgorithmPlayback.wait(
      nanoseconds: AlgorithmPlayback.scaledNanoseconds(
        delay,
        by: timeScale.wrappedValue
      )
    )
  }
}
