//
//  SelectionSort.swift
//  OhAlgoritmo
//
//  Created by Samuel Alarcón on 14/07/26.
//

import SwiftUI

struct SelectionSort {

  var values: Binding<[Int]>
  var activeIndices: Binding<Set<Int>>
  var sortedIndices: Binding<Set<Int>>
  var isRunning: Binding<Bool>
  var timeScale: Binding<Double>

  func selectionSort() async {
    let count = values.wrappedValue.count

    guard count > 1 else {
      await SortPlayback.finish(
        count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
        isRunning: isRunning, timeScale: timeScale)
      return
    }

    for startIndex in 0..<(count - 1) {
      var minimumIndex = startIndex

      for candidateIndex in (startIndex + 1)..<count {
        guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

        activeIndices.wrappedValue = [
          minimumIndex,
          candidateIndex,
        ]

        guard
          await SortPlayback.waitForStep(
            count: count,
            profile: .selection,
            timeScale: timeScale.wrappedValue
          )
        else {
          return
        }

        if values.wrappedValue[candidateIndex]
          < values.wrappedValue[minimumIndex]
        {
          minimumIndex = candidateIndex
        }
      }

      if minimumIndex != startIndex {
        var updatedValues = values.wrappedValue
        updatedValues.swapAt(
          startIndex,
          minimumIndex
        )

        withAnimation(
          .easeInOut(duration: 0.14)
        ) {
          values.wrappedValue = updatedValues
        }
      }

      sortedIndices.wrappedValue.insert(startIndex)
    }

    await SortPlayback.finish(
      count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
      isRunning: isRunning,
      timeScale: timeScale
    )
  }

}
