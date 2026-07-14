import SwiftUI

struct AlgorithmDescriptor: Identifiable {
  let type: AlgorithmType
  let name: String
  let shortDescription: String
  let complexity: String
  let wikipediaURL: URL
  let titleColor: Color

  var id: AlgorithmType { type }
}
