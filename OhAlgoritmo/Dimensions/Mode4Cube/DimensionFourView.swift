import SwiftUI

struct DimensionFourView: View {
  @Binding var sideLength: Int
  @Binding var selectedCoordinate: Coordinate3D?
  @Binding var checkingCoordinates: Set<Coordinate3D>
  @Binding var discardedCoordinates: Set<Coordinate3D>
  @Binding var sortValues: [Int]
  @Binding var activeSortIndices: Set<Int>
  @Binding var sortedSortIndices: Set<Int>
  let isSortingMode: Bool
  let dotColor: Color

  @State private var yaw: CGFloat = -0.62
  @State private var pitch: CGFloat = 0.48
  @State private var zoom: CGFloat = 0.82
  @State private var startingYaw: CGFloat = -0.62
  @State private var startingPitch: CGFloat = 0.48
  @State private var startingZoom: CGFloat = 0.82
  private let depthExpansion: CGFloat = 1

  var body: some View {
    GeometryReader { geometry in
      ZStack(alignment: .bottom) {
        Canvas { context, size in
          let projectedPoints = projectedPoints(canvasSize: size)
          CubeRenderer.draw(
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
        .modifier(
          CubeInteractionModifier(
            yaw: $yaw,
            pitch: $pitch,
            zoom: $zoom,
            startingYaw: $startingYaw,
            startingPitch: $startingPitch,
            startingZoom: $startingZoom,
            onTap: { selectPoint(at: $0, canvasSize: geometry.size) }
          )
        )

        Text("DRAG TO ROTATE  •  PINCH TO ZOOM")
          .font(.caption2)
          .fontWeight(.light)
          .foregroundStyle(.white.opacity(0.42))
          .padding(.bottom, 12)
          .allowsHitTesting(false)
      }
      .background(Color.black)
    }
    .aspectRatio(1, contentMode: .fit)
    .clipped()
    .accessibilityLabel(
      "Dimension 4 cube with \(sideLength * sideLength * sideLength) points"
    )
  }

  private func projectedPoints(canvasSize: CGSize) -> [ProjectedPoint3D] {
    CubeProjection.projectCube(
      sideLength: sideLength,
      canvasSize: canvasSize,
      yaw: yaw,
      pitch: pitch,
      zoom: zoom,
      depthExpansion: depthExpansion
    )
  }

  private func selectPoint(at location: CGPoint, canvasSize: CGSize) {
    guard !isSortingMode else { return }
    guard
      let coordinate = CubeHitTesting.closestCoordinate(
        to: location,
        among: projectedPoints(canvasSize: canvasSize)
      )
    else { return }
    withAnimation(.easeInOut(duration: 0.16)) {
      selectedCoordinate = selectedCoordinate == coordinate ? nil : coordinate
    }
  }
}

#Preview {
  DimensionFourView(
    sideLength: .constant(5),
    selectedCoordinate: .constant(nil),
    checkingCoordinates: .constant([]),
    discardedCoordinates: .constant([]),
    sortValues: .constant([
      2, 5, 1, 4, 3,
      4, 1, 3, 5, 2,
      1, 3, 5, 2, 4,
      5, 2, 4, 3, 1,
      3, 4, 2, 1, 5,
    ]),
    activeSortIndices: .constant([]),
    sortedSortIndices: .constant([]),
    isSortingMode: true,
    dotColor: .white
  )
}
