import SwiftUI

struct PowerIndicatorView: View {
  let number: Int
  let color: Color
  let isOn: Bool
  let isNext: Bool
  let hintGlitch: Bool
  let activeGlitch: Bool
  let isEnabled: Bool
  let action: () -> Void

  var body: some View {
    let isGlitching = (isNext && hintGlitch) || (isOn && activeGlitch)
      let visualOpacity = isOn ? 1.0 : (isNext && hintGlitch ? 0.30 : 0.1)
    Button(action: action) {
      ZStack {
        RoundedRectangle(cornerRadius: 2)
          .fill(color)
          .frame(width: 30, height: 30)
          .offset(x: 5, y: 5)
        RoundedRectangle(cornerRadius: 2)
          .fill(.white)
          .frame(width: 30, height: 30)
          .overlay { Text("\(number)").foregroundStyle(.black).offset(x: -2, y: -2) }
          .overlay { RoundedRectangle(cornerRadius: 2).stroke(.black, lineWidth: 3) }
      }
      .frame(width: 36, height: 36)
      .contentShape(Rectangle())
      .opacity(visualOpacity)
    }
    .buttonStyle(.plain)
    .frame(width: 40, height: 40)
    .contentShape(Rectangle())
    .allowsHitTesting(isEnabled)
    .scaleEffect(isOn ? 1 : 0.92)
    .offset(x: isGlitching ? (hintGlitch ? 2 : -1) : 0)
    .animation(.easeInOut(duration: 0.12), value: isOn)
    .animation(.linear(duration: 0.04), value: hintGlitch)
    .animation(.linear(duration: 0.04), value: activeGlitch)
    .accessibilityLabel("Power indicator \(number)")
    .accessibilityValue(isOn ? "On" : "Off")
    .accessibilityHint(isEnabled ? "Changes to dimension \(number)" : "Follow the dimension order")
  }
}
