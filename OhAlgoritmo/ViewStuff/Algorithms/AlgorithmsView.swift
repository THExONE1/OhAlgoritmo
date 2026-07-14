import SwiftUI

struct AlgorithmsView: View {
  @Binding var selectedAlgorithm: AlgorithmType
  let dimension: AppDimension

  var body: some View {
    ScrollView {
      LazyVStack(spacing: 16) {
        ForEach(AlgorithmCatalog.compatible(with: dimension)) { algorithm in
          AlgorithmCardView(
            algorithm: algorithm,
            isSelected: algorithm.type == selectedAlgorithm
          ) {
            selectedAlgorithm = algorithm.type
          }
        }
      }
      .padding()
    }
  }
}

#Preview {
  AlgorithmsView(
    selectedAlgorithm: .constant(.linear),
    dimension: .three
  )
}
