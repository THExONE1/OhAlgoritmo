import SwiftUI

struct SortingDotView: View {
  let columnValue: Int
  let row: Int
  let sideLength: Int
  let isActive: Bool
  let isSorted: Bool
  let baseColor: Color

  private var isFilled: Bool {
    row >= sideLength - columnValue
  }

  private var dotColor: Color {
    guard isFilled else { return baseColor.opacity(0.12) }
    if isActive { return .yellow }
    if isSorted { return .green }
    return baseColor
  }

  var body: some View {
    Circle()
      .fill(dotColor)
      .scaleEffect(isFilled ? 0.82 : 0.18)
      .opacity(isFilled ? 1 : 0.4)
      .animation(.easeInOut(duration: 0.12), value: columnValue)
      .animation(.linear(duration: 0.08), value: isActive)
      .animation(.easeOut(duration: 0.18), value: isSorted)
      .accessibilityLabel("Sorting value \(columnValue)")
      .accessibilityValue(
        isSorted ? "Sorted" : (isActive ? "Comparing" : "Waiting")
      )
  }
}
