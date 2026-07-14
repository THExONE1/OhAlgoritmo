import Foundation

enum PowerSequence {
  static let gridIndices = [2, 0, 1, 3]

  static func poweredState(for dimension: AppDimension) -> [Bool] {
    var state = Array(repeating: false, count: gridIndices.count)
    for step in 0..<dimension.rawValue {
      state[gridIndices[step]] = true
    }
    return state
  }

  static func dimension(for poweredState: [Bool]) -> AppDimension? {
    guard
      let sequenceIndex = gridIndices.lastIndex(
        where: { poweredState.indices.contains($0) && poweredState[$0] }
      )
    else { return nil }
    return AppDimension(rawValue: sequenceIndex + 1)
  }
}
