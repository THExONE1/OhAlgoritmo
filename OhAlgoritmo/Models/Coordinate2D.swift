import Foundation

struct Coordinate2D: Hashable {
  let coordX: Int
  let coordY: Int

  init(coordX: Int, coordY: Int) {
    self.coordX = coordX
    self.coordY = coordY
  }

  init(linearIndex: Int, sideLength: Int) {
    precondition(sideLength > 0)
    coordX = linearIndex % sideLength
    coordY = linearIndex / sideLength
  }

  func linearIndex(sideLength: Int) -> Int {
    coordY * sideLength + coordX
  }
}
