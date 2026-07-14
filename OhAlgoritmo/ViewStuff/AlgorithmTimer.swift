import Combine
import Foundation

@MainActor
final class AlgorithmTimer: ObservableObject {
  @Published private(set) var elapsedTime: TimeInterval = 0

  private var accumulatedTime: TimeInterval = 0
  private var startedAt: Date?
  private var updateTask: Task<Void, Never>?

  func start() {
    guard startedAt == nil else { return }
    startedAt = Date()
    updateTask?.cancel()
    updateTask = Task { [weak self] in
      while !Task.isCancelled {
        guard await AlgorithmPlayback.wait(nanoseconds: 50_000_000) else {
          return
        }
        self?.refresh()
      }
    }
  }

  func pause() {
    refresh()
    accumulatedTime = elapsedTime
    startedAt = nil
    updateTask?.cancel()
    updateTask = nil
  }

  func reset() {
    updateTask?.cancel()
    updateTask = nil
    accumulatedTime = 0
    startedAt = nil
    elapsedTime = 0
  }

  private func refresh() {
    guard let startedAt else { return }
    elapsedTime = accumulatedTime + Date().timeIntervalSince(startedAt)
  }
}
