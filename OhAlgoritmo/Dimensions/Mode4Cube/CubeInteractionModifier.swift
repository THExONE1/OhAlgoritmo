import SwiftUI

struct CubeInteractionModifier: ViewModifier {
  @Binding var yaw: CGFloat
  @Binding var pitch: CGFloat
  @Binding var zoom: CGFloat
  @Binding var startingYaw: CGFloat
  @Binding var startingPitch: CGFloat
  @Binding var startingZoom: CGFloat
  let onTap: (CGPoint) -> Void

  func body(content: Content) -> some View {
    content
      .contentShape(Rectangle())
      .gesture(rotationGesture)
      .simultaneousGesture(magnificationGesture)
      .simultaneousGesture(
        SpatialTapGesture().onEnded { onTap($0.location) }
      )
  }

  private var rotationGesture: some Gesture {
    DragGesture(minimumDistance: 8)
      .onChanged { value in
        yaw = startingYaw - value.translation.width * 0.012
        pitch = (startingPitch - value.translation.height * 0.012)
          .clamped(to: -1.25...1.25)
      }
      .onEnded { _ in
        startingYaw = yaw
        startingPitch = pitch
      }
  }

  private var magnificationGesture: some Gesture {
    MagnifyGesture()
      .onChanged { value in
        zoom = (startingZoom * value.magnification).clamped(to: 0.48...1.65)
      }
      .onEnded { _ in startingZoom = zoom }
  }
}
