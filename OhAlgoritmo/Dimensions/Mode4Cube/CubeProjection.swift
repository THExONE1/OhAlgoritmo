//
//  CubeProjection.swift
//  OhAlgoritmo
//
//  Created by Samuel Alarcón on 14/07/26.
//

import SwiftUI

struct ProjectedPoint3D {

  let coordinate: Coordinate3D
  let position: CGPoint
  let depth: CGFloat
  let perspectiveScale: CGFloat
}

enum CubeProjection {

  static func project(
    _ coordinate: Coordinate3D,
    sideLength: Int,
    canvasSize: CGSize,
    yaw: CGFloat,
    pitch: CGFloat,
    zoom: CGFloat,
    depthExpansion: CGFloat = 1
  ) -> ProjectedPoint3D {
    let cubeCenter =
      CGFloat(sideLength - 1) / 2

    let worldX =
      CGFloat(coordinate.x) - cubeCenter
    let worldY =
      CGFloat(coordinate.y) - cubeCenter
    let worldZ =
      (CGFloat(coordinate.z) - cubeCenter) * depthExpansion

    let cosineYaw = cos(yaw)
    let sineYaw = sin(yaw)

    let yawX =
      worldX * cosineYaw + worldZ * sineYaw
    let yawZ =
      -worldX * sineYaw + worldZ * cosineYaw

    let cosinePitch = cos(pitch)
    let sinePitch = sin(pitch)

    let pitchY =
      worldY * cosinePitch - yawZ * sinePitch
    let pitchZ =
      worldY * sinePitch + yawZ * cosinePitch

    let cameraDistance =
      max(5, CGFloat(sideLength) * 1.8)
    let perspective =
      cameraDistance / max(0.8, cameraDistance + pitchZ)

    let cubeSpan =
      max(1, CGFloat(sideLength - 1))
    let baseSpacing =
      min(
        canvasSize.width,
        canvasSize.height
      ) * 0.58 / cubeSpan

    let screenX =
      canvasSize.width / 2 + yawX * baseSpacing * perspective * zoom
    let screenY =
      canvasSize.height / 2 - pitchY * baseSpacing * perspective * zoom

    return ProjectedPoint3D(
      coordinate: coordinate,
      position: CGPoint(
        x: screenX,
        y: screenY
      ),
      depth: pitchZ,
      perspectiveScale:
        perspective.clamped(
          to: 0.55...1.6
        )
    )
  }

  static func projectCube(
    sideLength: Int,
    canvasSize: CGSize,
    yaw: CGFloat,
    pitch: CGFloat,
    zoom: CGFloat,
    depthExpansion: CGFloat = 1
  ) -> [ProjectedPoint3D] {
    Coordinate3D.cube(
      sideLength: sideLength
    )
    .map {
      project(
        $0,
        sideLength: sideLength,
        canvasSize: canvasSize,
        yaw: yaw,
        pitch: pitch,
        zoom: zoom,
        depthExpansion: depthExpansion
      )
    }
  }
}
