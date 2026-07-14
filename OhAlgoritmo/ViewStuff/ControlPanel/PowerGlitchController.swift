import Combine
import SwiftUI

@MainActor
final class PowerGlitchController: ObservableObject {
  @Published private(set) var hintGlitch = false
  @Published private(set) var activeGlitch = false

  func runHintLoop() async {
    while !Task.isCancelled {
      guard
        await AlgorithmPlayback.wait(
          nanoseconds: UInt64.random(in: 350_000_000...2_000_000_000)
        )
      else { return }
      await pulseHint()
    }
  }

  func runActiveLoop() async {
    while !Task.isCancelled {
      guard
        await AlgorithmPlayback.wait(
          nanoseconds: UInt64.random(in: 2_500_000_000...5_500_000_000)
        )
      else { return }
      await pulseActive()
    }
  }

  private func pulseHint() async {
    setHint(true)
    guard await AlgorithmPlayback.wait(nanoseconds: 55_000_000) else { return }
    setHint(false)
    guard await AlgorithmPlayback.wait(nanoseconds: 40_000_000) else { return }
    setHint(true)
    guard await AlgorithmPlayback.wait(nanoseconds: 45_000_000) else { return }
    hintGlitch = false
  }

  private func pulseActive() async {
    setActive(true, duration: 0.04)
    guard await AlgorithmPlayback.wait(nanoseconds: 65_000_000) else { return }
    setActive(false)
    guard await AlgorithmPlayback.wait(nanoseconds: 35_000_000) else { return }
    setActive(true)
    guard await AlgorithmPlayback.wait(nanoseconds: 45_000_000) else { return }
    activeGlitch = false
  }

  private func setHint(_ value: Bool) {
    withAnimation(.linear(duration: 0.03)) { hintGlitch = value }
  }

  private func setActive(_ value: Bool, duration: Double = 0.03) {
    withAnimation(.linear(duration: duration)) { activeGlitch = value }
  }
}
