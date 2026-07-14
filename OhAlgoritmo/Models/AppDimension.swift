import Foundation

enum AppDimension: Int, CaseIterable, Equatable {
  case one = 1
  case two
  case three
  case four

  var valueRange: ClosedRange<Int> {
    switch self {
    case .one: 1...1
    case .two: 1...32
    case .three: 2...32
    case .four: 1...8
    }
  }

  func label(for value: Int) -> String {
    switch self {
    case .one: "POINT"
    case .two: "\(value) POINTS"
    case .three: "\(value) X \(value)"
    case .four: "\(value) X \(value) X \(value)"
    }
  }
}
