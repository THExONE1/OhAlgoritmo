import SwiftUI

enum SpatialCrossAnimation {
  static func animate(
    checkingCoordinates: Binding<Set<Coordinate3D>>,
    from target: Coordinate3D,
    sideLength: Int
  ) async {
    for distance in 1..<sideLength {
      guard !Task.isCancelled else { return }
      let coordinates = axisCoordinates(
        at: distance,
        from: target,
        sideLength: sideLength
      )
      guard !coordinates.isEmpty else { continue }

      let duration = max(0.025, 0.34 * pow(0.58, Double(distance - 1)))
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

  private static func axisCoordinates(
    at distance: Int,
    from target: Coordinate3D,
    sideLength: Int
  ) -> Set<Coordinate3D> {
    let candidates = [
      Coordinate3D(x: target.x - distance, y: target.y, z: target.z),
      Coordinate3D(x: target.x + distance, y: target.y, z: target.z),
      Coordinate3D(x: target.x, y: target.y - distance, z: target.z),
      Coordinate3D(x: target.x, y: target.y + distance, z: target.z),
      Coordinate3D(x: target.x, y: target.y, z: target.z - distance),
      Coordinate3D(x: target.x, y: target.y, z: target.z + distance),
    ]
    return Set(candidates.filter { $0.isInside(sideLength: sideLength) })
  }
}
