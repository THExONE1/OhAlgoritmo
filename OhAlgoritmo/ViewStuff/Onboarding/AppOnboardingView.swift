import SwiftUI

struct AppOnboardingView: View {
  let onComplete: () -> Void

  @State private var selectedPage = 0
  private let pages = OnboardingPage.appPages

  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()

      VStack(spacing: 0) {
        header

        TabView(selection: $selectedPage) {
          ForEach(pages) { page in
            pageView(page)
              .tag(page.id)
          }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))

        progress
        actions
      }
    }
    .preferredColorScheme(.dark)
  }

  private var header: some View {
    HStack {
      Text("OH ALGORITMO")
        .font(.caption2.monospaced())
        .fontWeight(.semibold)
        .tracking(2)
        .foregroundStyle(.orangeSet)

      Spacer()

      Text("\(selectedPage + 1) / \(pages.count)")
        .font(.caption2.monospacedDigit())
        .foregroundStyle(.gray)
    }
    .padding(.horizontal, 24)
    .padding(.top, 18)
  }

  private func pageView(_ page: OnboardingPage) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 22) {
        Spacer(minLength: 28)

        Image(systemName: page.symbol)
          .font(.system(size: 58, weight: .ultraLight))
          .foregroundStyle(.orangeSet)
          .symbolEffect(.pulse, options: .repeating.speed(0.35))
          .frame(height: 72)

        Text(page.eyebrow)
          .font(.caption.monospaced())
          .fontWeight(.medium)
          .tracking(2)
          .foregroundStyle(.orangeSet)

        Text(page.title)
          .font(.system(size: 31, weight: .black, design: .rounded))
          .foregroundStyle(.white)

        Text(page.explanation)
          .font(.body)
          .foregroundStyle(.white.opacity(0.78))
          .lineSpacing(5)

        VStack(alignment: .leading, spacing: 14) {
          ForEach(page.details, id: \.self) { detail in
            HStack(alignment: .top, spacing: 11) {
              Rectangle()
                .fill(.orangeSet)
                .frame(width: 6, height: 6)
                .padding(.top, 7)

              Text(detail)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.68))
            }
          }
        }

        Spacer(minLength: 20)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, 28)
    }
  }

  private var progress: some View {
    HStack(spacing: 6) {
      ForEach(pages.indices, id: \.self) { index in
        Capsule()
          .fill(index == selectedPage ? Color.orangeSet : Color.gray.opacity(0.28))
          .frame(width: index == selectedPage ? 24 : 7, height: 4)
      }
    }
    .animation(.easeInOut(duration: 0.2), value: selectedPage)
    .padding(.vertical, 18)
  }

  private var actions: some View {
    HStack(spacing: 12) {
      if selectedPage > 0 {
        Button("BACK") {
          withAnimation { selectedPage -= 1 }
        }
        .buttonStyle(OnboardingButtonStyle(isPrimary: false))
      }

      Button(selectedPage == pages.count - 1 ? "ENTER" : "NEXT") {
        if selectedPage == pages.count - 1 {
          onComplete()
        } else {
          withAnimation { selectedPage += 1 }
        }
      }
      .buttonStyle(OnboardingButtonStyle(isPrimary: true))
    }
    .padding(.horizontal, 22)
    .padding(.bottom, 16)
  }
}

private struct OnboardingButtonStyle: ButtonStyle {
  let isPrimary: Bool

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(.caption.monospaced())
      .fontWeight(.bold)
      .tracking(1.5)
      .foregroundStyle(isPrimary ? .black : .white)
      .frame(maxWidth: .infinity)
      .frame(height: 48)
      .background(isPrimary ? Color.orangeSet : Color.white.opacity(0.08))
      .overlay {
        Rectangle()
          .stroke(isPrimary ? Color.orangeSet : Color.white.opacity(0.22), lineWidth: 1)
      }
      .scaleEffect(configuration.isPressed ? 0.97 : 1)
      .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
  }
}

#Preview {
  AppOnboardingView(onComplete: {})
}
