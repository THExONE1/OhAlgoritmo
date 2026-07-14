import SwiftUI

enum AlgorithmPlayback {
  static func waitUntilRunning(_ isRunning: Binding<Bool>) async -> Bool {
    while !isRunning.wrappedValue {
      guard !Task.isCancelled else { return false }
      guard await wait(nanoseconds: 50_000_000) else { return false }
    }
    return !Task.isCancelled
  }

  static func wait(nanoseconds: UInt64) async -> Bool {
    do {
      try await Task.sleep(nanoseconds: nanoseconds)
      return !Task.isCancelled
    } catch {
      return false
    }
  }

  static func scaledNanoseconds(_ baseDelay: UInt64, by timeScale: Double) -> UInt64 {
    UInt64(Double(baseDelay) / timeScale.clamped(to: 0.35...3))
  }
}
