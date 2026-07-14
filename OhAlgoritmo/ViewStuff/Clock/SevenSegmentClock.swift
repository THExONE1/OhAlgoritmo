import SwiftUI

struct SevenSegmentClock: View {
  let isRunning: Bool
  let elapsedTime: TimeInterval

  private let maximumTime: TimeInterval = 600

  var body: some View {
    GeometryReader { geometry in
      TimelineView(.periodic(from: .now, by: 0.1)) { _ in
        let currentTime = displayedTime
        let minutes = Int(currentTime) / 60
        let seconds = Int(currentTime) % 60
        let tenths = Int(currentTime * 10) % 10
        let minutesActive = minutes > 0
        let secondsTensActive = minutesActive || seconds >= 10
        let secondsOnesActive = secondsTensActive || seconds > 0
        let tenthsActive = currentTime > 0
        let colonIsOn = !isRunning || Int(currentTime * 2).isMultiple(of: 2)

        HStack(spacing: 7) {
          digit(minutes, active: minutesActive)
          BlinkingColonView(
            isOn: colonIsOn,
            onColor: digitColor(active: tenthsActive),
            offColor: offColor(active: tenthsActive)
          )
          .frame(width: geometry.size.width * 0.04)
          digit(seconds / 10, active: secondsTensActive)
          digit(seconds % 10, active: secondsOnesActive)
          BlinkingColonView(
            isOn: colonIsOn,
            onColor: digitColor(active: tenthsActive),
            offColor: offColor(active: tenthsActive)
          )
          .frame(width: geometry.size.width * 0.04)
          digit(tenths, active: tenthsActive)
        }
      }
    }
    .accessibilityLabel("Cronómetro digital")
  }

  private func digit(_ number: Int, active: Bool) -> some View {
    SevenSegmentDigitView(
      number: number,
      digitColor: digitColor(active: active),
      offColor: offColor(active: active)
    )
  }

  private func digitColor(active: Bool) -> Color {
    active ? .white : .gray.opacity(0.45)
  }

  private func offColor(active: Bool) -> Color {
    active ? .white.opacity(0.06) : .gray.opacity(0.04)
  }

  private var displayedTime: TimeInterval {
    max(0, elapsedTime).truncatingRemainder(dividingBy: maximumTime)
  }
}

#Preview {
  SevenSegmentClock(isRunning: false, elapsedTime: 0)
    .frame(height: 80)
    .padding(24)
    .background(Color.black)
}
