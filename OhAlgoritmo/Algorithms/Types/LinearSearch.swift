import SwiftUI

struct LinearSearch {
  var checkingXY: Binding<Set<Coordinate2D>>
  var selectXY: Binding<Coordinate2D?>
  var isOn: Binding<Bool>
  var selectedValue: Binding<Int>
  var isRunning: Binding<Bool>
  let dimension: AppDimension
  var timeScale: Binding<Double>

  func linearSearch() async {
    let sideLength = selectedValue.wrappedValue
    let elementCount =
      dimension == .three
      ? sideLength * sideLength
      : sideLength

    for index in 0..<elementCount {
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }
      let actual = coordinate(for: index, sideLength: sideLength)
      checkingXY.wrappedValue = [actual]
      isOn.wrappedValue = true

      let delay = AlgorithmPlayback.scaledNanoseconds(
        300_000_000,
        by: timeScale.wrappedValue
      )
      guard await AlgorithmPlayback.wait(nanoseconds: delay) else { return }
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

      if actual == selectXY.wrappedValue || dimension == .one {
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
}
