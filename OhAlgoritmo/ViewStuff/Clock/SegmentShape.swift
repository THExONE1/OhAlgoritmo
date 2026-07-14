import SwiftUI

struct SegmentShape: Shape {
  enum Orientation {
    case horizontal
    case vertical
  }

  let orientation: Orientation

  func path(in rect: CGRect) -> Path {
    var path = Path()
    switch orientation {
    case .horizontal:
      let cut = rect.height / 2
      path.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
      path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.minY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
      path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.maxY))
      path.addLine(to: CGPoint(x: rect.minX + cut, y: rect.maxY))
      path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
    case .vertical:
      let cut = rect.width / 2
      path.move(to: CGPoint(x: rect.midX, y: rect.minY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cut))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cut))
      path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
      path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cut))
      path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cut))
    }
    path.closeSubpath()
    return path
  }
}
