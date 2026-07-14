import SwiftUI

struct AlgorithmCardView: View {
  let algorithm: AlgorithmDescriptor
  let isSelected: Bool
  let onSelect: () -> Void

  var body: some View {
    ZStack(alignment: .topTrailing) {
      Button(action: onSelect) {
        RoundedRectangle(cornerRadius: 20)
          .fill(.black)
          .frame(height: 110)
          .overlay(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 6) {
              Text(algorithm.name)
                .font(.headline)
                .foregroundStyle(
                  isSelected ? algorithm.titleColor : .white
                )
              Text(algorithm.shortDescription)
                .font(.subheadline)
                .foregroundStyle(.white)
            }
            .padding()
            .padding(.trailing, 36)
          }
          .overlay(alignment: .bottomTrailing) {
            Text(algorithm.complexity)
              .font(.headline.bold())
              .foregroundStyle(.white)
              .padding()
          }
      }
      .buttonStyle(.plain)

      Link(destination: algorithm.wikipediaURL) {
        Image(systemName: "info.circle.fill")
          .font(.title2)
          .foregroundStyle(.blue)
      }
      .buttonStyle(.plain)
      .padding(12)
    }
    .opacity(isSelected ? 1 : 0.5)
    .animation(.easeInOut(duration: 0.2), value: isSelected)
  }
}
