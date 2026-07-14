import SwiftUI

struct PointDimensionView: View {
  @Binding var isOn: Bool
  @Binding var selectXY: Coordinate2D?
  @Binding var checkingXY: Set<Coordinate2D>
  let dotColor: Color

  private let pointCoordinate = Coordinate2D(coordX: 0, coordY: 0)

  var body: some View {
    ZStack {
      Color.black
      DotAnimation(
        onColor: .yellow,
        offColor: dotColor,
        selectedColor: .redSet,
        selfCoordinate: pointCoordinate,
        isDiscarded: false,
        selectedCoordinate: $selectXY,
        checkingCoordinates: $checkingXY,
        isOn: $isOn
      )
      .frame(width: 16, height: 16)
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityLabel("Dimension 1 point")
  }
}
