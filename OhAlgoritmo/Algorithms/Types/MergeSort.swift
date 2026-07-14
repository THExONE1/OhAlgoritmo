//
//  MergeSort.swift
//  OhAlgoritmo
//
//  Created by Samuel Alarcón on 14/07/26.
//

import SwiftUI

struct MergeSort {

  var values: Binding<[Int]>
  var activeIndices: Binding<Set<Int>>
  var sortedIndices: Binding<Set<Int>>
  var isRunning: Binding<Bool>
  var timeScale: Binding<Double>

  func mergeSort() async {
    let count = values.wrappedValue.count

    guard count > 1 else {
      await SortPlayback.finish(
        count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
        isRunning: isRunning, timeScale: timeScale)
      return
    }

    var runWidth = 1

    while runWidth < count {
      var leftIndex = 0
      let isFinalPass = runWidth * 2 >= count

      while leftIndex < count {
        let middleIndex = min(
          leftIndex + runWidth,
          count
        )
        let rightIndex = min(
          leftIndex + runWidth * 2,
          count
        )

        if middleIndex < rightIndex {
          let completed = await merge(
            left: leftIndex,
            middle: middleIndex,
            right: rightIndex,
            count: count,
            isFinalPass: isFinalPass
          )

          guard completed else { return }
        }

        leftIndex += runWidth * 2
      }

      runWidth *= 2
    }

    await SortPlayback.finish(
      count: count, activeIndices: activeIndices, sortedIndices: sortedIndices,
      isRunning: isRunning,
      timeScale: timeScale
    )
  }

  private func merge(
    left: Int,
    middle: Int,
    right: Int,
    count: Int,
    isFinalPass: Bool
  ) async -> Bool {
    let leftValues = Array(
      values.wrappedValue[left..<middle]
    )
    let rightValues = Array(
      values.wrappedValue[middle..<right]
    )

    var leftOffset = 0
    var rightOffset = 0

    for destination in left..<right {
      guard await AlgorithmPlayback.waitUntilRunning(isRunning) else {
        return false
      }

      var comparedIndices: Set<Int> = []

      if leftOffset < leftValues.count {
        comparedIndices.insert(left + leftOffset)
      }

      if rightOffset < rightValues.count {
        comparedIndices.insert(middle + rightOffset)
      }

      activeIndices.wrappedValue = comparedIndices

      guard
        await SortPlayback.waitForStep(
          count: count,
          profile: .merge,
          timeScale: timeScale.wrappedValue
        )
      else {
        return false
      }

      let nextValue: Int

      if rightOffset >= rightValues.count
        || (leftOffset < leftValues.count
          && leftValues[leftOffset]
            <= rightValues[rightOffset])
      {
        nextValue = leftValues[leftOffset]
        leftOffset += 1
      } else {
        nextValue = rightValues[rightOffset]
        rightOffset += 1
      }

      var updatedValues = values.wrappedValue
      updatedValues[destination] = nextValue

      withAnimation(
        .easeInOut(duration: 0.12)
      ) {
        values.wrappedValue = updatedValues
      }

      if isFinalPass {
        sortedIndices.wrappedValue.insert(destination)
      }
    }

    return true
  }

}
