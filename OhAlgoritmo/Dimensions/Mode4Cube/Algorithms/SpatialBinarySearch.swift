import SwiftUI

struct SpatialBinarySearch {
  var checkingCoordinates: Binding<Set<Coordinate3D>>
  var discardedCoordinates: Binding<Set<Coordinate3D>>
  var selectedCoordinate: Binding<Coordinate3D?>
  var sideLength: Binding<Int>
  var isRunning: Binding<Bool>
  var timeScale: Binding<Double>

  func search() async {
    guard let target = selectedCoordinate.wrappedValue else {
      isRunning.wrappedValue = false
      return
    }

    let length = sideLength.wrappedValue
    let targetIndex = target.linearIndex(sideLength: length)
    var minimumIndex = 0
    var maximumIndex = length * length * length - 1

    while minimumIndex <= maximumIndex {
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }
      let middleIndex = minimumIndex + (maximumIndex - minimumIndex) / 2
      let actual = Coordinate3D(
        linearIndex: middleIndex,
        sideLength: length
      )
      checkingCoordinates.wrappedValue = [actual]
      let delay = AlgorithmPlayback.scaledNanoseconds(
        300_000_000,
        by: timeScale.wrappedValue
      )
      guard await AlgorithmPlayback.wait(nanoseconds: delay) else { return }
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

      if middleIndex == targetIndex {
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
      if targetIndex < middleIndex {
        discard(indices: middleIndex...maximumIndex, sideLength: length)
        maximumIndex = middleIndex - 1
      } else {
        discard(indices: minimumIndex...middleIndex, sideLength: length)
        minimumIndex = middleIndex + 1
      }
    }

    checkingCoordinates.wrappedValue = []
    isRunning.wrappedValue = false
  }

  private func discard(indices: ClosedRange<Int>, sideLength: Int) {
    let coordinates = Set(
      indices.map { Coordinate3D(linearIndex: $0, sideLength: sideLength) }
    )
    withAnimation(.easeInOut(duration: 0.28)) {
      discardedCoordinates.wrappedValue.formUnion(coordinates)
    }
  }
}
