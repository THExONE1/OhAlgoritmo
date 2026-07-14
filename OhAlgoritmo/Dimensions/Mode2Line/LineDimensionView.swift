import SwiftUI

struct LineDimensionView: View {
  @Binding var selectedValue: Int
  @Binding var numActive: Bool
  @Binding var isOn: Bool
  @Binding var selectXY: Coordinate2D?
  @Binding var checkingXY: Set<Coordinate2D>
  @Binding var discardedXY: Set<Coordinate2D>
  let dotColor: Color

  var body: some View {
    GeometryReader { geometry in
      ScrollView(.horizontal, showsIndicators: true) {
        HStack(spacing: 18) {
          ForEach(0..<selectedValue, id: \.self) { index in
            VStack(spacing: 8) {
              DotAnimation(
                onColor: .yellow,
                offColor: dotColor,
                selectedColor: .redSet,
                selfCoordinate: Coordinate2D(coordX: index, coordY: 0),
                isDiscarded: discardedXY.contains(
                  Coordinate2D(coordX: index, coordY: 0)
                ),
                selectedCoordinate: $selectXY,
                checkingCoordinates: $checkingXY,
                isOn: $isOn
              )
              .frame(width: 34, height: 34)

              if numActive {
                Text("\(index + 1)")
                  .font(.caption2)
                  .foregroundStyle(.white)
              }
            }
          }
        }
        .frame(
          minWidth: max(0, geometry.size.width - 32),
          minHeight: geometry.size.height
        )
        .padding(.horizontal, 16)
      }
      .background(Color.black)
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityLabel("Dimension 2 line with \(selectedValue) points")
  }
}
