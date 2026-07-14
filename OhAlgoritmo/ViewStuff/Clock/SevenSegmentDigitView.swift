import SwiftUI

struct SevenSegmentDigitView: View {
  let number: Int
  let digitColor: Color
  let offColor: Color

  private static let segmentMap: [[Bool]] = [
    [true, true, true, true, true, true, false],
    [false, true, true, false, false, false, false],
    [true, true, false, true, true, false, true],
    [true, true, true, true, false, false, true],
    [false, true, true, false, false, true, true],
    [true, false, true, true, false, true, true],
    [true, false, true, true, true, true, true],
    [true, true, true, false, false, false, false],
    [true, true, true, true, true, true, true],
    [true, true, true, true, false, true, true],
  ]

  private var segments: [Bool] {
    Self.segmentMap.indices.contains(number)
      ? Self.segmentMap[number]
      : Self.segmentMap[0]
  }

  var body: some View {
    GeometryReader { geometry in
      let width = geometry.size.width
      let height = geometry.size.height
      let thickness = width * 0.14
      let horizontalWidth = width - thickness * 1.6
      let verticalHeight = height / 2 - thickness * 1.15

      ZStack {
        horizontal(index: 0, width: horizontalWidth, thickness: thickness)
          .position(x: width / 2, y: thickness / 2)
        vertical(index: 1, height: verticalHeight, thickness: thickness)
          .position(x: width - thickness / 2, y: height * 0.25)
        vertical(index: 2, height: verticalHeight, thickness: thickness)
          .position(x: width - thickness / 2, y: height * 0.75)
        horizontal(index: 3, width: horizontalWidth, thickness: thickness)
          .position(x: width / 2, y: height - thickness / 2)
        vertical(index: 4, height: verticalHeight, thickness: thickness)
          .position(x: thickness / 2, y: height * 0.75)
        vertical(index: 5, height: verticalHeight, thickness: thickness)
          .position(x: thickness / 2, y: height * 0.25)
        horizontal(index: 6, width: horizontalWidth, thickness: thickness)
          .position(x: width / 2, y: height / 2)
      }
    }
  }

  private func horizontal(index: Int, width: CGFloat, thickness: CGFloat) -> some View {
    SegmentShape(orientation: .horizontal)
      .fill(segments[index] ? digitColor : offColor)
      .frame(width: width, height: thickness)
  }

  private func vertical(index: Int, height: CGFloat, thickness: CGFloat) -> some View {
    SegmentShape(orientation: .vertical)
      .fill(segments[index] ? digitColor : offColor)
      .frame(width: thickness, height: height)
  }
}
