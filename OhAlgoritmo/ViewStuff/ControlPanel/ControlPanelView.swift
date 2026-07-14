import SwiftUI

struct ControlPanelView: View {
  @Binding var isRunning: Bool
  let elapsedTime: TimeInterval
  let currentDimension: AppDimension
  let dimensionErrorBlink: Bool
  let onDimensionRequest: (AppDimension) -> Void

  @State private var poweredOn = PowerSequence.poweredState(for: .one)
  @StateObject private var glitch = PowerGlitchController()

  private let colors: [Color] = [.orangeSet, .redSet, .pinkSet, .blueSet]

  var body: some View {
    Rectangle()
      .fill(.black)
      .frame(height: 200)
      .overlay {
        HStack {
          VStack(spacing: 12) {
            ForEach(PowerSequence.gridIndices.indices, id: \.self) { item in
              let gridIndex = PowerSequence.gridIndices[item]
              PowerIndicatorView(
                number: item + 1,
                color: colors[item],
                isOn: poweredOn[gridIndex],
                isNext: nextActivationIndex == gridIndex,
                hintGlitch: glitch.hintGlitch,
                activeGlitch: glitch.activeGlitch,
                isEnabled: canSelectIndicator(item + 1),
                action: { selectIndicator(item + 1) }
              )
            }
          }
          .padding(10)
          Spacer()
          ControlPanelStatusView(
            isRunning: isRunning,
            elapsedTime: elapsedTime,
            currentDimension: currentDimension,
            dimensionErrorBlink: dimensionErrorBlink
          )
          Spacer()
          VStack {
            ZStack {
              Image("DimensionCounter")
                .resizable()
                .scaledToFit()
                .frame(width: 140, height: 140)
                .padding(.horizontal, -10)
              PowerGridView(
                poweredOn: $poweredOn,
                hintGlitch: glitch.hintGlitch,
                activeGlitch: glitch.activeGlitch,
                onDimensionRequest: onDimensionRequest
              )
              .frame(width: 160, height: 160)
            }
            Spacer()
          }
        }
      }
      .onChange(of: currentDimension) { _, dimension in
        withAnimation(.easeInOut(duration: 0.12)) {
          poweredOn = PowerSequence.poweredState(for: dimension)
        }
      }
      .onChange(of: dimensionErrorBlink) { _, isBlinking in
        guard isBlinking else { return }
        withAnimation(.easeInOut(duration: 0.12)) {
          poweredOn = PowerSequence.poweredState(for: currentDimension)
        }
      }
      .task { await glitch.runHintLoop() }
      .task { await glitch.runActiveLoop() }
  }

  private var nextActivationIndex: Int? {
    PowerSequence.gridIndices.first { !poweredOn[$0] }
  }

  private func canSelectIndicator(_ number: Int) -> Bool {
    guard let dimension = AppDimension(rawValue: number) else { return false }
    return abs(dimension.rawValue - currentDimension.rawValue) == 1
  }

  private func selectIndicator(_ number: Int) {
    guard let dimension = AppDimension(rawValue: number),
      canSelectIndicator(number)
    else { return }

    withAnimation(.easeInOut(duration: 0.12)) {
      poweredOn = PowerSequence.poweredState(for: dimension)
    }
    onDimensionRequest(dimension)
  }
}

#Preview {
  ControlPanelView(
    isRunning: .constant(false),
    elapsedTime: 0,
    currentDimension: .one,
    dimensionErrorBlink: false,
    onDimensionRequest: { _ in }
  )
}
