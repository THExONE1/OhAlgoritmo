import CoreGraphics

enum CubeHitTesting {
  static func closestCoordinate(
    to location: CGPoint,
    among points: [ProjectedPoint3D],
    maximumDistance: CGFloat = 28
  ) -> Coordinate3D? {
    guard
      let closest = points.min(by: {
        distance(from: $0.position, to: location) < distance(from: $1.position, to: location)
      }), distance(from: closest.position, to: location) <= maximumDistance
    else {
      return nil
    }
    return closest.coordinate
  }

  private static func distance(from first: CGPoint, to second: CGPoint) -> CGFloat {
    hypot(first.x - second.x, first.y - second.y)
  }
}
