//
//  BubbleSort.swift
//  OhAlgoritmo
//
//  Created by Samuel Alarcón on 14/07/26.
//

import SwiftUI

struct BubbleSort {

  var values: Binding<[Int]>
  var activeIndices: Binding<Set<Int>>
  var sortedIndices: Binding<Set<Int>>
  var isRunning: Binding<Bool>
  var timeScale: Binding<Double>

  func bubbleSort() async {
    let count = values.wrappedValue.count

    guard count > 1 else {
      await SortPlayback.finish(
        count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
        isRunning: isRunning, timeScale: timeScale)
      return
    }

    for endIndex in stride(
      from: count - 1,
      through: 1,
      by: -1
    ) {
      var swapped = false

      for index in 0..<endIndex {
        guard await AlgorithmPlayback.waitUntilRunning(isRunning) else { return }

        activeIndices.wrappedValue = [
          index,
          index + 1,
        ]

        guard
          await SortPlayback.waitForStep(
            count: count,
            profile: .bubble,
            timeScale: timeScale.wrappedValue
          )
        else {
          return
        }

        if values.wrappedValue[index]
          > values.wrappedValue[index + 1]
        {
          var updatedValues = values.wrappedValue
          updatedValues.swapAt(index, index + 1)

          withAnimation(
            .easeInOut(duration: 0.12)
          ) {
            values.wrappedValue = updatedValues
          }

          swapped = true
        }
      }

      sortedIndices.wrappedValue.insert(endIndex)

      if !swapped {
        break
      }
    }

    await SortPlayback.finish(
      count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
      isRunning: isRunning,
      timeScale: timeScale
    )
  }

}
