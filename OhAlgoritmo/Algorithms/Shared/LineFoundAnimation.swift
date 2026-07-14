import SwiftUI

enum LineFoundAnimation {
  static func animate(
    checkingCoordinates: Binding<Set<Coordinate2D>>,
    from target: Coordinate2D,
    pointCount: Int
  ) async {
    for distance in 1..<pointCount {
      guard !Task.isCancelled else { return }

      let coordinates = Set(
        [
          Coordinate2D(coordX: target.coordX - distance, coordY: 0),
          Coordinate2D(coordX: target.coordX + distance, coordY: 0),
        ].filter { (0..<pointCount).contains($0.coordX) }
      )
      guard !coordinates.isEmpty else { continue }

      let duration = max(0.02, 0.34 * pow(0.58, Double(distance - 1)))
      withAnimation(.easeOut(duration: duration)) {
        checkingCoordinates.wrappedValue.formUnion(coordinates)
      }

      guard
        await AlgorithmPlayback.wait(
          nanoseconds: UInt64(duration * 1_000_000_000)
        )
      else { return }
    }
  }
}
