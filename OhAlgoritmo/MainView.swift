import SwiftUI

struct MainView: View {
  @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

  @State private var selectedValue = 1
  @State private var numActive = false
  @State private var isOn = false
  @State private var selectedCoordinate2D: Coordinate2D?
  @State private var checkingCoordinates2D: Set<Coordinate2D> = []
  @State private var discardedCoordinates2D: Set<Coordinate2D> = []
  @State private var selectedCoordinate3D: Coordinate3D?
  @State private var checkingCoordinates3D: Set<Coordinate3D> = []
  @State private var discardedCoordinates3D: Set<Coordinate3D> = []
  @State private var sortValues: [Int] = []
  @State private var activeSortIndices: Set<Int> = []
  @State private var sortedSortIndices: Set<Int> = []
  @State private var isRunning = false
  @State private var isAlgorithmsPresented = false
  @State private var selectedAlgorithm: AlgorithmType = .linear
  @State private var currentDimension: AppDimension = .one
  @State private var algorithmTask: Task<Void, Never>?
  @State private var searchTimeScale = 1.0
  @State private var dotColor: Color = .white
  @State private var dimensionFourAttempts = 0
  @State private var hasUnlockedDimensionFour = false
  @State private var dimensionErrorBlink = false
  @State private var isOnboardingPresented = false

  @StateObject private var timer = AlgorithmTimer()
  @StateObject private var transition = DimensionTransitionController()

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack {
          ScrollerView(
            selectedValue: $selectedValue,
            dimension: currentDimension
          )
          .padding(.bottom)

          VStack(spacing: 0) {
            
            dimensionContent
                  .overlay(alignment: .topLeading) {
                    Text("DIMENTION COUNT = \(currentDimension.rawValue)")
                      .font(.system(size: 10, weight: .medium, design: .monospaced))
                      .foregroundStyle(.orangeSet)
                      .padding(5)
                      .allowsHitTesting(false)
                  }
                  .padding(.top)
              
            MainControlsView(
              isRunning: isRunning,
              onReset: resetAll,
              onTogglePlay: togglePlay
            )
              
            ControlPanelView(
              isRunning: $isRunning,
              elapsedTime: timer.elapsedTime,
              currentDimension: currentDimension,
              dimensionErrorBlink: dimensionErrorBlink,
              onDimensionRequest: requestDimension
            )
              VisualizationSettingsView(
                searchTimeScale: $searchTimeScale,
                dotColor: $dotColor,
                isTimeControlEnabled: true
              )
          }
        }
        .sheet(isPresented: $isAlgorithmsPresented) {
          AlgorithmsView(
            selectedAlgorithm: $selectedAlgorithm,
            dimension: currentDimension
          )
          .presentationDetents([.medium, .large])
        }
      }
      .ignoresSafeArea()
      .toolbar {
        ToolbarItemGroup {
          Button {
            isAlgorithmsPresented.toggle()
          } label: {
            Image(systemName: "line.3.horizontal")
          }
        }
      }
    }
    .fullScreenCover(isPresented: $isOnboardingPresented) {
      AppOnboardingView {
        hasCompletedOnboarding = true
        isOnboardingPresented = false
      }
      .interactiveDismissDisabled()
    }
    .dimensionTransition(using: transition)
    .onAppear(perform: prepareVisualization)
    .onAppear {
      if !hasCompletedOnboarding {
        isOnboardingPresented = true
      }
    }
    .onChange(of: selectedValue) { _, _ in resetAll() }
    .onChange(of: selectedAlgorithm) { _, _ in prepareForAlgorithmChange() }
    .onChange(of: isRunning) { _, running in
      if !running { timer.pause() }
    }
  }

  @ViewBuilder
  private var dimensionContent: some View {
    switch currentDimension {
    case .one:
      PointDimensionView(
        isOn: $isOn,
        selectXY: $selectedCoordinate2D,
        checkingXY: $checkingCoordinates2D,
        dotColor: dotColor
      )
    case .two:
      LineDimensionView(
        selectedValue: $selectedValue,
        numActive: $numActive,
        isOn: $isOn,
        selectXY: $selectedCoordinate2D,
        checkingXY: $checkingCoordinates2D,
        discardedXY: $discardedCoordinates2D,
        dotColor: dotColor
      )
    case .three:
      GridDimensionView(
        selectedValue: $selectedValue,
        numActive: $numActive,
        isOn: $isOn,
        selectXY: $selectedCoordinate2D,
        checkingXY: $checkingCoordinates2D,
        discardedXY: $discardedCoordinates2D,
        sortValues: $sortValues,
        activeSortIndices: $activeSortIndices,
        sortedSortIndices: $sortedSortIndices,
        isSortingMode: selectedAlgorithm.isSorting,
        dotColor: dotColor
      )
    case .four:
      DimensionFourView(
        sideLength: $selectedValue,
        selectedCoordinate: $selectedCoordinate3D,
        checkingCoordinates: $checkingCoordinates3D,
        discardedCoordinates: $discardedCoordinates3D,
        sortValues: $sortValues,
        activeSortIndices: $activeSortIndices,
        sortedSortIndices: $sortedSortIndices,
        isSortingMode: selectedAlgorithm.isSorting,
        dotColor: dotColor
      )
    }
  }

  private func togglePlay() {
    isRunning.toggle()
    guard isRunning else {
      timer.pause()
      return
    }

    timer.start()
    guard algorithmTask == nil else { return }

    checkingCoordinates2D = []
    checkingCoordinates3D = []
    discardedCoordinates2D = []
    discardedCoordinates3D = []
    activeSortIndices = []
    isOn = false

    if selectedAlgorithm.isSorting && sortedSortIndices.count == sortValues.count {
      prepareSortValues()
    }

    let runner = AlgorithmRunner(
      algorithm: selectedAlgorithm,
      dimension: currentDimension,
      selectedValue: $selectedValue,
      isRunning: $isRunning,
      isOn: $isOn,
      selectedCoordinate2D: $selectedCoordinate2D,
      checkingCoordinates2D: $checkingCoordinates2D,
      discardedCoordinates2D: $discardedCoordinates2D,
      selectedCoordinate3D: $selectedCoordinate3D,
      checkingCoordinates3D: $checkingCoordinates3D,
      discardedCoordinates3D: $discardedCoordinates3D,
      sortValues: $sortValues,
      activeSortIndices: $activeSortIndices,
      sortedSortIndices: $sortedSortIndices,
      searchTimeScale: $searchTimeScale
    )

    algorithmTask = Task {
      await runner.run()
      algorithmTask = nil
    }
  }

  private func requestDimension(_ dimension: AppDimension) {
    guard !transition.isTransitioning,
      dimension != currentDimension
    else { return }

    stopCurrentAlgorithm()

    if dimension == .four && !hasUnlockedDimensionFour {
      dimensionFourAttempts += 1

      if dimensionFourAttempts < 3 {
        Task {
          async let transitionBlinks: Void = blinkDimensionError(times: 3)
          await transition.perform {
            applyDimension(.three)
          }
          await transitionBlinks
          await blinkDimensionError(times: 3)
        }
        return
      }

      hasUnlockedDimensionFour = true
    }

    Task {
      await transition.perform {
        applyDimension(dimension)
      }
    }
  }

  @MainActor
  private func blinkDimensionError(times: Int) async {
    for _ in 0..<times {
      withAnimation(.linear(duration: 0.06)) {
        dimensionErrorBlink = true
      }
      guard await AlgorithmPlayback.wait(nanoseconds: 140_000_000) else { break }

      withAnimation(.linear(duration: 0.06)) {
        dimensionErrorBlink = false
      }
      guard await AlgorithmPlayback.wait(nanoseconds: 120_000_000) else { break }
    }
    dimensionErrorBlink = false
  }

  private func applyDimension(_ dimension: AppDimension) {
    currentDimension = dimension
    selectedValue = selectedValue.clamped(to: dimension.valueRange)

    if !selectedAlgorithm.isCompatible(with: dimension) {
      selectedAlgorithm = .linear
    }

    selectedCoordinate2D = nil
    selectedCoordinate3D = nil
    checkingCoordinates2D = []
    checkingCoordinates3D = []
    discardedCoordinates2D = []
    discardedCoordinates3D = []
    prepareVisualization()
  }

  private func prepareForAlgorithmChange() {
    stopCurrentAlgorithm()
    timer.reset()
    prepareVisualization()
  }

  private func resetAll() {
    stopCurrentAlgorithm()
    timer.reset()
    selectedCoordinate2D = nil
    selectedCoordinate3D = nil
    checkingCoordinates2D = []
    checkingCoordinates3D = []
    discardedCoordinates2D = []
    discardedCoordinates3D = []
    prepareVisualization()
  }

  private func stopCurrentAlgorithm() {
    isRunning = false
    timer.pause()
    algorithmTask?.cancel()
    algorithmTask = nil
    checkingCoordinates2D = []
    checkingCoordinates3D = []
    discardedCoordinates2D = []
    discardedCoordinates3D = []
    activeSortIndices = []
    isOn = false
  }

  private func prepareVisualization() {
    if (currentDimension == .three || currentDimension == .four)
      && selectedAlgorithm.isSorting
    {
      prepareSortValues()
      selectedCoordinate2D = nil
      numActive = false
    } else {
      sortValues = []
      activeSortIndices = []
      sortedSortIndices = []
      numActive = selectedAlgorithm == .binary
    }
  }

  private func prepareSortValues() {
    let columnCount =
      currentDimension == .four
      ? selectedValue * selectedValue
      : selectedValue

    sortValues = (0..<columnCount)
      .map { $0 % selectedValue + 1 }
      .shuffled()
    activeSortIndices = []
    sortedSortIndices = []
  }
}

#Preview {
  MainView()
}
