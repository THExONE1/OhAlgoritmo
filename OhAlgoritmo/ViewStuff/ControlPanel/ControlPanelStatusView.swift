import SwiftUI

struct ControlPanelStatusView: View {
  let isRunning: Bool
  let elapsedTime: TimeInterval
  let currentDimension: AppDimension
  let dimensionErrorBlink: Bool

  var body: some View {
    VStack {
      SevenSegmentClock(isRunning: isRunning, elapsedTime: elapsedTime)
        .frame(width: 120, height: 60)
        .padding(.vertical, 22)
      HStack {
        Image(systemName: "play.fill")
          .foregroundStyle(isRunning ? .white : .gray.opacity(0.45))
          .animation(.easeInOut(duration: 0.15), value: isRunning)
        HStack(spacing: 4) {
          Image(systemName: "eye.trianglebadge.exclamationmark.fill")
          Text(currentDimension == .four ? "3D" : "ERROR")
        }
        .foregroundStyle(
          dimensionErrorBlink
            ? Color.redSet
            : (currentDimension == .four ? Color.blueSet : .gray.opacity(0.45))
        )
        .opacity(dimensionErrorBlink || currentDimension == .four ? 1 : 0.55)
        .animation(.linear(duration: 0.06), value: dimensionErrorBlink)
        .animation(.easeInOut(duration: 0.15), value: currentDimension)
      }
      Spacer()
    }
  }
}
