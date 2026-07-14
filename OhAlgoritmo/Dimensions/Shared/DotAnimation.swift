import SwiftUI

struct DotAnimation: View {
  let onColor: Color
  let offColor: Color
  let selectedColor: Color
  let selfCoordinate: Coordinate2D
  let isDiscarded: Bool

  @Binding var selectedCoordinate: Coordinate2D?
  @Binding var checkingCoordinates: Set<Coordinate2D>
  @Binding var isOn: Bool

  var body: some View {
    Group {
      if selectedCoordinate == selfCoordinate {
        Button(action: toggleSelection) {
          Circle().fill(selectedColor)
        }
      } else if checkingCoordinates.contains(selfCoordinate) {
        GeometryReader { geometry in
          Button(action: toggleCheckingState) {
            RoundedRectangle(
              cornerRadius: isOn
                ? geometry.size.height * 0.1
                : geometry.size.width
            )
            .fill(isOn ? onColor : offColor)
            .frame(
              width: isOn
                ? geometry.size.width * 0.7
                : geometry.size.width,
              height: isOn
                ? geometry.size.height * 0.7
                : geometry.size.height
            )
            .frame(
              width: geometry.size.width,
              height: geometry.size.height
            )
            .rotationEffect(isOn ? .degrees(45) : .zero)
          }
        }
        .transition(.scale(scale: 0.15).combined(with: .opacity))
      } else {
        Button(action: toggleSelection) {
          Circle().fill(isDiscarded ? Color.gray.opacity(0.45) : offColor)
        }
        .animation(.easeInOut(duration: 0.28), value: isDiscarded)
      }
    }
  }

  private func toggleCheckingState() {
    withAnimation {
      isOn.toggle()
      if checkingCoordinates.contains(selfCoordinate) {
        checkingCoordinates.remove(selfCoordinate)
      } else {
        checkingCoordinates.insert(selfCoordinate)
      }
    }
  }

  private func toggleSelection() {
    withAnimation {
      selectedCoordinate =
        selectedCoordinate == selfCoordinate
        ? nil
        : selfCoordinate
    }
  }
}

#Preview {
  DotAnimation(
    onColor: .yellow,
    offColor: .blue,
    selectedColor: .red,
    selfCoordinate: Coordinate2D(coordX: 0, coordY: 0),
    isDiscarded: false,
    selectedCoordinate: .constant(nil),
    checkingCoordinates: .constant([]),
    isOn: .constant(false)
  )
  .scaledToFit()
}
