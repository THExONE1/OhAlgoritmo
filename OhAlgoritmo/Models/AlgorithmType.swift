import Foundation

enum AlgorithmType: String, CaseIterable, Identifiable, Equatable {
  case linear
  case binary
  case bubble
  case selection
  case insertion
  case merge

  var id: Self { self }

  var isSorting: Bool {
    switch self {
    case .bubble, .selection, .insertion, .merge: true
    case .linear, .binary: false
    }
  }

  func isCompatible(with dimension: AppDimension) -> Bool {
    switch dimension {
    case .one: self == .linear
    case .two: self == .linear || self == .binary
    case .three, .four: true
    }
  }
}
