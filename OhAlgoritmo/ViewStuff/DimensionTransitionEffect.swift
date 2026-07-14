import Combine
import SwiftUI

@MainActor
final class DimensionTransitionController: ObservableObject {
  @Published private(set) var isTransitioning = false
  @Published private(set) var offset = CGSize.zero
  @Published private(set) var scale: CGFloat = 1
  @Published private(set) var contentOpacity = 1.0
  @Published private(set) var flashOpacity = 0.0
  @Published private(set) var hueRotation = 0.0

  func perform(applyDimension: @MainActor () -> Void) async {
    guard !isTransitioning else { return }
    isTransitioning = true
    await playBurst(steps: 10)
    applyDimension()
    await playBurst(steps: 6)
    reset()
    isTransitioning = false
  }

  private func playBurst(steps: Int) async {
    for step in 0..<steps {
      withAnimation(.linear(duration: 0.035)) {
        offset = CGSize(
          width: CGFloat.random(in: -18...18),
          height: CGFloat.random(in: -9...9)
        )
        scale = CGFloat.random(in: 0.97...1.035)
        contentOpacity =
          step.isMultiple(of: 3)
          ? 0.28
          : Double.random(in: 0.72...0.96)
        flashOpacity = Double.random(in: 0.12...0.48)
        hueRotation = Double.random(in: -35...35)
      }
      guard await AlgorithmPlayback.wait(nanoseconds: 48_000_000) else {
        break
      }
    }
  }

  private func reset() {
    withAnimation(.easeOut(duration: 0.16)) {
      offset = .zero
      scale = 1
      contentOpacity = 1
      flashOpacity = 0
      hueRotation = 0
    }
  }
}

struct DimensionTransitionEffect: ViewModifier {
  @ObservedObject var controller: DimensionTransitionController

  func body(content: Content) -> some View {
    ZStack {
      content
        .allowsHitTesting(!controller.isTransitioning)
        .scaleEffect(controller.scale)
        .offset(controller.offset)
        .opacity(controller.contentOpacity)
        .hueRotation(.degrees(controller.hueRotation))
      glitchOverlay.allowsHitTesting(false)
    }
    .preferredColorScheme(controller.isTransitioning ? .dark : nil)
  }

  private var glitchOverlay: some View {
    ZStack {
      Color.white.opacity(controller.flashOpacity)
      Color.redSet
        .opacity(controller.flashOpacity * 0.35)
        .blendMode(.screen)
        .offset(x: -12)
      Color.blueSet
        .opacity(controller.flashOpacity * 0.3)
        .blendMode(.screen)
        .offset(x: 12)
      VStack(spacing: 5) {
        ForEach(0..<80, id: \.self) { line in
          Rectangle()
            .fill(line.isMultiple(of: 3) ? .white : .clear)
            .frame(height: 1)
        }
      }
      .opacity(controller.flashOpacity * 0.65)
    }
    .ignoresSafeArea()
  }
}

extension View {
  func dimensionTransition(using controller: DimensionTransitionController) -> some View {
    modifier(DimensionTransitionEffect(controller: controller))
  }
}
