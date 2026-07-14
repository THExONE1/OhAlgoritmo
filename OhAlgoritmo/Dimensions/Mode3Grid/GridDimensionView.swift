import SwiftUI

struct GridDimensionView: View {
  @Binding var selectedValue: Int
  @Binding var numActive: Bool
  @Binding var isOn: Bool
  @Binding var selectXY: Coordinate2D?
  @Binding var checkingXY: Set<Coordinate2D>
  @Binding var discardedXY: Set<Coordinate2D>
  @Binding var sortValues: [Int]
  @Binding var activeSortIndices: Set<Int>
  @Binding var sortedSortIndices: Set<Int>

  let isSortingMode: Bool
  let dotColor: Color

  var body: some View {
    Grid(horizontalSpacing: selectedValue > 32 ? 1 : nil) {
      if numActive && !isSortingMode {
        GridRow {
          GridCounterMark(value: 0, sideLength: selectedValue)
            .hidden()

          ForEach(0..<selectedValue, id: \.self) { item in
            GridCounterMark(value: item + 1, sideLength: selectedValue)
              .accessibilityLabel("Column \(item + 1)")
          }
        }
      }

      ForEach(0..<selectedValue, id: \.self) { coordY in
        GridRow {
          if numActive && !isSortingMode {
            GridCounterMark(value: coordY + 1, sideLength: selectedValue)
              .accessibilityLabel("Row \(coordY + 1)")
          }

          ForEach(0..<selectedValue, id: \.self) { coordX in
            if isSortingMode {
              SortingDotView(
                columnValue: sortValue(at: coordX),
                row: coordY,
                sideLength: selectedValue,
                isActive: activeSortIndices.contains(coordX),
                isSorted: sortedSortIndices.contains(coordX),
                baseColor: dotColor
              )
              .scaledToFit()
            } else {
              DotAnimation(
                onColor: .yellow,
                offColor: dotColor,
                selectedColor: .redSet,
                selfCoordinate: Coordinate2D(coordX: coordX, coordY: coordY),
                isDiscarded: discardedXY.contains(
                  Coordinate2D(coordX: coordX, coordY: coordY)
                ),
                selectedCoordinate: $selectXY,
                checkingCoordinates: $checkingXY,
                isOn: $isOn
              )
              .scaledToFit()
            }
          }
        }
      }
    }
    .padding()
    .background(Color.black)
  }

  private func sortValue(at index: Int) -> Int {
    guard sortValues.indices.contains(index) else { return 0 }
    return sortValues[index]
  }
}
