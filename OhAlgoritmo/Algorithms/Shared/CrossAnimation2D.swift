import SwiftUI

enum CrossAnimation2D {
  static func animate(
    checkingCoordinates: Binding<Set<Coordinate2D>>,
    from target: Coordinate2D,
    sideLength: Int
  ) async {
    for distance in 1..<sideLength {
      guard !Task.isCancelled else { return }
      let coordinates = coordinates(
        at: distance,
        from: target,
        sideLength: sideLength
      )
      guard !coordinates.isEmpty else { continue }

      let duration = duration(for: distance)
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

  private static func coordinates(
    at distance: Int,
    from target: Coordinate2D,
    sideLength: Int
  ) -> Set<Coordinate2D> {
    let candidates = [
      Coordinate2D(coordX: target.coordX - distance, coordY: target.coordY),
      Coordinate2D(coordX: target.coordX + distance, coordY: target.coordY),
      Coordinate2D(coordX: target.coordX, coordY: target.coordY - distance),
      Coordinate2D(coordX: target.coordX, coordY: target.coordY + distance),
    ]
    return Set(
      candidates.filter {
        (0..<sideLength).contains($0.coordX) && (0..<sideLength).contains($0.coordY)
      })
  }

  private static func duration(for distance: Int) -> Double {
    max(0.02, 0.34 * pow(0.58, Double(distance - 1)))
  }
}
