//
//  InsertionSort.swift
//  OhAlgoritmo
//
//  Created by Samuel Alarcón on 14/07/26.
//

import SwiftUI

struct InsertionSort {

  var values: Binding<[Int]>
  var activeIndices: Binding<Set<Int>>
  var sortedIndices: Binding<Set<Int>>
  var isRunning: Binding<Bool>
  var timeScale: Binding<Double>

  func insertionSort() async {
    let count = values.wrappedValue.count

    guard count > 1 else {
      await SortPlayback.finish(
        count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
        isRunning: isRunning, timeScale: timeScale)
      return
    }

    sortedIndices.wrappedValue = [0]

    for currentIndex in 1..<count {
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

      let valueToInsert =
        values.wrappedValue[currentIndex]
      var insertionIndex = currentIndex

      while insertionIndex > 0 {
        guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

        activeIndices.wrappedValue = [
          insertionIndex - 1,
          insertionIndex,
        ]

        guard
          await SortPlayback.waitForStep(
            count: count,
            profile: .insertion,
            timeScale: timeScale.wrappedValue
          )
        else {
          return
        }

        if values.wrappedValue[insertionIndex - 1]
          <= valueToInsert
        {
          break
        }

        var updatedValues = values.wrappedValue
        updatedValues[insertionIndex] =
          updatedValues[insertionIndex - 1]

        withAnimation(
          .easeInOut(duration: 0.12)
        ) {
          values.wrappedValue = updatedValues
        }

        insertionIndex -= 1
      }

      var updatedValues = values.wrappedValue
      updatedValues[insertionIndex] = valueToInsert

      withAnimation(
        .easeInOut(duration: 0.12)
      ) {
        values.wrappedValue = updatedValues
      }

      sortedIndices.wrappedValue.formUnion(
        0...currentIndex
      )
    }

    await SortPlayback.finish(
      count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
      isRunning: isRunning,
      timeScale: timeScale
    )
  }

}
