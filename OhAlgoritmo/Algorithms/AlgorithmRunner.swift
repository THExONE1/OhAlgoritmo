import SwiftUI

struct AlgorithmRunner {
  let algorithm: AlgorithmType
  let dimension: AppDimension
  var selectedValue: Binding<Int>
  var isRunning: Binding<Bool>
  var isOn: Binding<Bool>
  var selectedCoordinate2D: Binding<Coordinate2D?>
  var checkingCoordinates2D: Binding<Set<Coordinate2D>>
  var discardedCoordinates2D: Binding<Set<Coordinate2D>>
  var selectedCoordinate3D: Binding<Coordinate3D?>
  var checkingCoordinates3D: Binding<Set<Coordinate3D>>
  var discardedCoordinates3D: Binding<Set<Coordinate3D>>
  var sortValues: Binding<[Int]>
  var activeSortIndices: Binding<Set<Int>>
  var sortedSortIndices: Binding<Set<Int>>
  var searchTimeScale: Binding<Double>

  func run() async {
    switch algorithm {
    case .linear:
      await runLinearSearch()
    case .binary:
      await runBinarySearch()
    case .bubble:
      await BubbleSort(
        values: sortValues,
        activeIndices: activeSortIndices,
        sortedIndices: sortedSortIndices,
        isRunning: isRunning,
        timeScale: searchTimeScale
      ).bubbleSort()
    case .selection:
      await SelectionSort(
        values: sortValues,
        activeIndices: activeSortIndices,
        sortedIndices: sortedSortIndices,
        isRunning: isRunning,
        timeScale: searchTimeScale
      ).selectionSort()
    case .insertion:
      await InsertionSort(
        values: sortValues,
        activeIndices: activeSortIndices,
        sortedIndices: sortedSortIndices,
        isRunning: isRunning,
        timeScale: searchTimeScale
      ).insertionSort()
    case .merge:
      await MergeSort(
        values: sortValues,
        activeIndices: activeSortIndices,
        sortedIndices: sortedSortIndices,
        isRunning: isRunning,
        timeScale: searchTimeScale
      ).mergeSort()
    }
  }

  private func runLinearSearch() async {
    if dimension == .four {
      await SpatialLinearSearch(
        checkingCoordinates: checkingCoordinates3D,
        selectedCoordinate: selectedCoordinate3D,
        sideLength: selectedValue,
        isRunning: isRunning,
        timeScale: searchTimeScale
      ).search()
    } else {
      await LinearSearch(
        checkingXY: checkingCoordinates2D,
        selectXY: selectedCoordinate2D,
        isOn: isOn,
        selectedValue: selectedValue,
        isRunning: isRunning,
        dimension: dimension,
        timeScale: searchTimeScale
      ).linearSearch()
    }
  }

  private func runBinarySearch() async {
    if dimension == .four {
      await SpatialBinarySearch(
        checkingCoordinates: checkingCoordinates3D,
        discardedCoordinates: discardedCoordinates3D,
        selectedCoordinate: selectedCoordinate3D,
        sideLength: selectedValue,
        isRunning: isRunning,
        timeScale: searchTimeScale
      ).search()
    } else {
      await BinarySearch(
        checkingXY: checkingCoordinates2D,
        discardedXY: discardedCoordinates2D,
        selectXY: selectedCoordinate2D,
        isOn: isOn,
        selectedValue: selectedValue,
        isRunning: isRunning,
        dimension: dimension,
        timeScale: searchTimeScale
      ).binarySearch()
    }
  }
}
