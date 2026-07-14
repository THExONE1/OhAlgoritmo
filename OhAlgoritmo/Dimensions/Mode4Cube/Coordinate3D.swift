//
//  Coordinate3D.swift
//  OhAlgoritmo
//
//  Created by Samuel Alarcón on 14/07/26.
//

import Foundation

struct Coordinate3D: Hashable {

  let x: Int
  let y: Int
  let z: Int

  init(x: Int, y: Int, z: Int) {
    self.x = x
    self.y = y
    self.z = z
  }

  init(
    linearIndex: Int,
    sideLength: Int
  ) {
    precondition(sideLength > 0)

    let layerSize = sideLength * sideLength

    z = linearIndex / layerSize

    let indexInsideLayer =
      linearIndex % layerSize

    y = indexInsideLayer / sideLength
    x = indexInsideLayer % sideLength
  }

  func linearIndex(
    sideLength: Int
  ) -> Int {
    z * sideLength * sideLength + y * sideLength + x
  }

  func isInside(
    sideLength: Int
  ) -> Bool {
    (0..<sideLength).contains(x) && (0..<sideLength).contains(y) && (0..<sideLength).contains(z)
  }

  static func cube(
    sideLength: Int
  ) -> [Coordinate3D] {
    guard sideLength > 0 else { return [] }

    return (0..<(sideLength * sideLength * sideLength))
      .map {
        Coordinate3D(
          linearIndex: $0,
          sideLength: sideLength
        )
      }
  }
}
