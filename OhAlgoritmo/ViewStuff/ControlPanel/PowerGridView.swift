import SwiftUI

private enum PowerGestureMode {
  case activating
  case deactivating
}

struct PowerGridView: View {
  @Binding var poweredOn: [Bool]
  let hintGlitch: Bool
  let activeGlitch: Bool
  let onDimensionRequest: (AppDimension) -> Void

  @State private var gestureMode: PowerGestureMode?
  @State private var lastVisitedIndex: Int?

  var body: some View {
    GeometryReader { geometry in
      VStack(spacing: 0) {
        HStack(spacing: 0) {
          cell(index: 0)
          cell(index: 1)
        }
        HStack(spacing: 0) {
          cell(index: 2)
          cell(index: 3)
        }
      }
      .contentShape(Rectangle())
      .gesture(
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
          .onChanged { gesture in
            guard let index = cellIndex(at: gesture.location, in: geometry.size) else {
              return
            }
            processCell(index)
          }
          .onEnded { _ in
            commitDimensionChange()
            gestureMode = nil
            lastVisitedIndex = nil
          }
      )
    }
  }

  @ViewBuilder
  private func cell(index: Int) -> some View {
    let isNext = nextActivationIndex == index
    let isGlitching = (isNext && hintGlitch) || (poweredOn[index] && activeGlitch)
    Rectangle()
      .fill(.black)
      .opacity(
        poweredOn[index]
          ? (activeGlitch ? 0.70 : 0.01)
          : (isNext && hintGlitch ? 0.70 : 1)
      )
      .offset(x: isGlitching ? (hintGlitch ? 2 : -1) : 0)
      .animation(.easeInOut(duration: 0.12), value: poweredOn[index])
      .animation(.linear(duration: 0.04), value: hintGlitch)
      .animation(.linear(duration: 0.04), value: activeGlitch)
      .accessibilityLabel("Grid button \(index + 1)")
      .accessibilityValue(poweredOn[index] ? "On" : "Off")
      .accessibilityAddTraits(.isButton)
      .accessibilityAction { processStandaloneCell(index) }
  }

  private func processStandaloneCell(_ index: Int) {
    gestureMode = nil
    lastVisitedIndex = nil
    processCell(index)
    commitDimensionChange()
    gestureMode = nil
    lastVisitedIndex = nil
  }

  private func cellIndex(at location: CGPoint, in size: CGSize) -> Int? {
    guard location.x >= 0, location.y >= 0,
      location.x < size.width, location.y < size.height
    else { return nil }
    let column = location.x < size.width / 2 ? 0 : 1
    let row = location.y < size.height / 2 ? 0 : 1
    return row * 2 + column
  }

  private func processCell(_ index: Int) {
    guard lastVisitedIndex != index else { return }
    lastVisitedIndex = index
    if gestureMode == nil {
      if nextActivationIndex == index {
        gestureMode = .activating
      } else if nextDeactivationIndex == index {
        gestureMode = .deactivating
      }
    }
    guard let gestureMode else { return }

    switch gestureMode {
    case .activating where nextActivationIndex == index:
      withAnimation(.easeInOut(duration: 0.12)) { poweredOn[index] = true }
    case .deactivating where nextDeactivationIndex == index:
      withAnimation(.easeInOut(duration: 0.12)) { poweredOn[index] = false }
    default:
      return
    }
  }

  private func commitDimensionChange() {
    guard let dimension = PowerSequence.dimension(for: poweredOn) else { return }
    onDimensionRequest(dimension)
  }

  private var nextActivationIndex: Int? {
    PowerSequence.gridIndices.first { !poweredOn[$0] }
  }

  private var nextDeactivationIndex: Int? {
    PowerSequence.gridIndices.reversed().first {
      $0 != PowerSequence.gridIndices[0] && poweredOn[$0]
    }
  }
}
