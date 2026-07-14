import SwiftUI

struct BinarySearch {
  var checkingXY: Binding<Set<Coordinate2D>>
  var discardedXY: Binding<Set<Coordinate2D>>
  var selectXY: Binding<Coordinate2D?>
  var isOn: Binding<Bool>
  var selectedValue: Binding<Int>
  var isRunning: Binding<Bool>
  let dimension: AppDimension
  var timeScale: Binding<Double>

  func binarySearch() async {
    guard let selectedCoordinate = selectXY.wrappedValue else {
      isRunning.wrappedValue = false
      return
    }

    let sideLength = selectedValue.wrappedValue
    let targetIndex =
      dimension == .three
      ? selectedCoordinate.linearIndex(sideLength: sideLength)
      : selectedCoordinate.coordX
    var minimumIndex = 0
    var maximumIndex =
      dimension == .three
      ? sideLength * sideLength - 1
      : sideLength - 1

    while minimumIndex <= maximumIndex {
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }
      let middleIndex = minimumIndex + (maximumIndex - minimumIndex) / 2
      let actual = coordinate(for: middleIndex, sideLength: sideLength)
      checkingXY.wrappedValue = [actual]
      isOn.wrappedValue = true

      let delay = AlgorithmPlayback.scaledNanoseconds(
        300_000_000,
        by: timeScale.wrappedValue
      )
      guard await AlgorithmPlayback.wait(nanoseconds: delay) else { return }
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

      if middleIndex == targetIndex {
        isRunning.wrappedValue = false
        checkingXY.wrappedValue = [actual]
        if dimension == .three {
          await CrossAnimation2D.animate(
            checkingCoordinates: checkingXY,
            from: actual,
            sideLength: sideLength
          )
        } else if dimension == .two {
          await LineFoundAnimation.animate(
            checkingCoordinates: checkingXY,
            from: actual,
            pointCount: sideLength
          )
        }
        return
      }

      checkingXY.wrappedValue.remove(actual)
      isOn.wrappedValue = false
      if targetIndex < middleIndex {
        discard(indices: middleIndex...maximumIndex, sideLength: sideLength)
        maximumIndex = middleIndex - 1
      } else {
        discard(indices: minimumIndex...middleIndex, sideLength: sideLength)
        minimumIndex = middleIndex + 1
      }
    }

    checkingXY.wrappedValue = []
    isOn.wrappedValue = false
    isRunning.wrappedValue = false
  }

  private func coordinate(for index: Int, sideLength: Int) -> Coordinate2D {
    dimension == .three
      ? Coordinate2D(linearIndex: index, sideLength: sideLength)
      : Coordinate2D(coordX: index, coordY: 0)
  }

  private func discard(indices: ClosedRange<Int>, sideLength: Int) {
    let coordinates = Set(
      indices.map { coordinate(for: $0, sideLength: sideLength) }
    )
    withAnimation(.easeInOut(duration: 0.28)) {
      discardedXY.wrappedValue.formUnion(coordinates)
    }
  }
}
