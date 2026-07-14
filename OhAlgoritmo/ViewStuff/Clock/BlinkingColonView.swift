import SwiftUI

struct BlinkingColonView: View {
  let isOn: Bool
  let onColor: Color
  let offColor: Color

  var body: some View {
    GeometryReader { geometry in
      let dotSize = geometry.size.width * 0.8
      VStack(spacing: geometry.size.height * 0.25) {
        Circle().fill(isOn ? onColor : offColor)
          .frame(width: dotSize, height: dotSize)
        Circle().fill(isOn ? onColor : offColor)
          .frame(width: dotSize, height: dotSize)
      }
      .frame(width: geometry.size.width, height: geometry.size.height)
    }
    .animation(.linear(duration: 0.08), value: isOn)
  }
}
