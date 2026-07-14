import SwiftUI

struct MainControlsView: View {
  let isRunning: Bool
  let onReset: () -> Void
  let onTogglePlay: () -> Void

  var body: some View {
    ZStack {
      BackgroundLines().frame(height: 66)
      HStack {
        Spacer()
        controlButton(title: "RESET", color: .orangeSet, action: onReset)
        Spacer()
        controlButton(
          title: isRunning ? "STOP" : "PLAY",
          color: .black,
          action: onTogglePlay
        )
        Spacer()
      }
    }
  }

  private func controlButton(
    title: String,
    color: Color,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Rectangle()
        .fill(color)
        .frame(width: 120, height: 66)
        .overlay {
          Text(title)
            .foregroundStyle(.white)
            .fontWeight(.light)
            .font(.system(size: 20))
        }
    }
  }
}
