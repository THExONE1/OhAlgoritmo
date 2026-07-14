import SwiftUI

enum CubeRenderer {
  static func draw(
    context: inout GraphicsContext,
    projectedPoints: [ProjectedPoint3D],
    sideLength: Int,
    selectedCoordinate: Coordinate3D?,
    checkingCoordinates: Set<Coordinate3D>,
    discardedCoordinates: Set<Coordinate3D>,
    sortValues: [Int],
    activeSortIndices: Set<Int>,
    sortedSortIndices: Set<Int>,
    isSortingMode: Bool,
    dotColor: Color
  ) {
    drawEdges(
      context: &context,
      projectedPoints: projectedPoints,
      sideLength: sideLength
    )
    drawPoints(
      context: &context,
      projectedPoints: projectedPoints,
      sideLength: sideLength,
      selectedCoordinate: selectedCoordinate,
      checkingCoordinates: checkingCoordinates,
      discardedCoordinates: discardedCoordinates,
      sortValues: sortValues,
      activeSortIndices: activeSortIndices,
      sortedSortIndices: sortedSortIndices,
      isSortingMode: isSortingMode,
      dotColor: dotColor
    )
  }

  private static func drawEdges(
    context: inout GraphicsContext,
    projectedPoints: [ProjectedPoint3D],
    sideLength: Int
  ) {
    guard sideLength > 1 else { return }
    let edgeValues = [0, sideLength - 1]
    let corners = edgeValues.flatMap { x in
      edgeValues.flatMap { y in
        edgeValues.map { z in Coordinate3D(x: x, y: y, z: z) }
      }
    }
    let projected = Dictionary(
      uniqueKeysWithValues: projectedPoints.map { ($0.coordinate, $0) }
    )

    for firstIndex in corners.indices {
      for secondIndex in corners.indices where secondIndex > firstIndex {
        let first = corners[firstIndex]
        let second = corners[secondIndex]
        let changedAxes =
          (first.x == second.x ? 0 : 1) + (first.y == second.y ? 0 : 1)
          + (first.z == second.z ? 0 : 1)
        guard changedAxes == 1,
          let start = projected[first],
          let end = projected[second]
        else { continue }

        var edge = Path()
        edge.move(to: start.position)
        edge.addLine(to: end.position)
        context.stroke(edge, with: .color(.white.opacity(0.13)), lineWidth: 0.8)
      }
    }
  }

  private static func drawPoints(
    context: inout GraphicsContext,
    projectedPoints: [ProjectedPoint3D],
    sideLength: Int,
    selectedCoordinate: Coordinate3D?,
    checkingCoordinates: Set<Coordinate3D>,
    discardedCoordinates: Set<Coordinate3D>,
    sortValues: [Int],
    activeSortIndices: Set<Int>,
    sortedSortIndices: Set<Int>,
    isSortingMode: Bool,
    dotColor: Color
  ) {
    let depthSpan = max(1, CGFloat(sideLength))
    for point in projectedPoints.sorted(by: { $0.depth > $1.depth }) {
      let isSelected = selectedCoordinate == point.coordinate
      let isChecking = checkingCoordinates.contains(point.coordinate)
      let isDiscarded = discardedCoordinates.contains(point.coordinate)
      let columnIndex = point.coordinate.z * sideLength + point.coordinate.x
      let columnValue =
        sortValues.indices.contains(columnIndex)
        ? sortValues[columnIndex] : 0
      let isFilledColumnPoint = point.coordinate.y < columnValue
      let isActiveColumn = activeSortIndices.contains(columnIndex)
      let isSortedColumn = sortedSortIndices.contains(columnIndex)
      let normalizedDepth = (point.depth + depthSpan) / (depthSpan * 2)
      let depthOpacity = (0.38 + (1 - normalizedDepth) * 0.62)
        .clamped(to: 0.28...1)
      let baseRadius: CGFloat
      if isSortingMode {
        baseRadius = isFilledColumnPoint ? 3.65 : 1.35
      } else {
        baseRadius = isSelected || isChecking ? 6.2 : 3.15
      }
      let radius = baseRadius * point.perspectiveScale
      let color = pointColor(
        isSortingMode: isSortingMode,
        isFilledColumnPoint: isFilledColumnPoint,
        isActiveColumn: isActiveColumn,
        isSortedColumn: isSortedColumn,
        isSelected: isSelected,
        isChecking: isChecking,
        isDiscarded: isDiscarded,
        dotColor: dotColor
      )
      let rect = CGRect(
        x: point.position.x - radius,
        y: point.position.y - radius,
        width: radius * 2,
        height: radius * 2
      )
      context.fill(
        Path(ellipseIn: rect),
        with: .color(
          color.opacity(
            pointOpacity(
              isSortingMode: isSortingMode,
              isFilledColumnPoint: isFilledColumnPoint,
              isSelected: isSelected,
              isChecking: isChecking,
              depthOpacity: depthOpacity
            )
          )
        )
      )
    }
  }

  private static func pointColor(
    isSortingMode: Bool,
    isFilledColumnPoint: Bool,
    isActiveColumn: Bool,
    isSortedColumn: Bool,
    isSelected: Bool,
    isChecking: Bool,
    isDiscarded: Bool,
    dotColor: Color
  ) -> Color {
    if isSortingMode {
      guard isFilledColumnPoint else { return dotColor }
      if isActiveColumn { return .yellow }
      if isSortedColumn { return .green }
      return dotColor
    }

    if isSelected { return .redSet }
    if isChecking { return .yellow }
    if isDiscarded { return .gray.opacity(0.45) }
    return dotColor
  }

  private static func pointOpacity(
    isSortingMode: Bool,
    isFilledColumnPoint: Bool,
    isSelected: Bool,
    isChecking: Bool,
    depthOpacity: Double
  ) -> Double {
    if isSortingMode {
      return isFilledColumnPoint ? depthOpacity : depthOpacity * 0.12
    }
    return isSelected || isChecking ? 1 : depthOpacity
  }
}
