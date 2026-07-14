import SwiftUI

enum AlgorithmCatalog {
  static let all: [AlgorithmDescriptor] = [
    AlgorithmDescriptor(
      type: .linear,
      name: "Linear Search",
      shortDescription: "Checks each element one by one until it finds the target.",
      complexity: "O(n)",
      wikipediaURL: URL(string: "https://en.wikipedia.org/wiki/Linear_search")!,
      titleColor: .orangeSet
    ),
    AlgorithmDescriptor(
      type: .binary,
      name: "Binary Search",
      shortDescription: "Repeatedly divides a sorted array in half.",
      complexity: "O(log n)",
      wikipediaURL: URL(string: "https://en.wikipedia.org/wiki/Binary_search_algorithm")!,
      titleColor: .blueSet
    ),
    AlgorithmDescriptor(
      type: .bubble,
      name: "Bubble Sort",
      shortDescription: "Repeatedly swaps adjacent elements until sorted.",
      complexity: "O(n²)",
      wikipediaURL: URL(string: "https://en.wikipedia.org/wiki/Bubble_sort")!,
      titleColor: .pinkSet
    ),
    AlgorithmDescriptor(
      type: .selection,
      name: "Selection Sort",
      shortDescription: "Finds the smallest value and places it first.",
      complexity: "O(n²)",
      wikipediaURL: URL(string: "https://en.wikipedia.org/wiki/Selection_sort")!,
      titleColor: .redSet
    ),
    AlgorithmDescriptor(
      type: .insertion,
      name: "Insertion Sort",
      shortDescription: "Builds a sorted section one element at a time.",
      complexity: "O(n²)",
      wikipediaURL: URL(string: "https://en.wikipedia.org/wiki/Insertion_sort")!,
      titleColor: .green
    ),
    AlgorithmDescriptor(
      type: .merge,
      name: "Merge Sort",
      shortDescription: "Divides the array and merges sorted halves.",
      complexity: "O(n log n)",
      wikipediaURL: URL(string: "https://en.wikipedia.org/wiki/Merge_sort")!,
      titleColor: .purple
    ),
  ]

  static func compatible(with dimension: AppDimension) -> [AlgorithmDescriptor] {
    all.filter { $0.type.isCompatible(with: dimension) }
  }
}
