//
//  Scroller.swift
//  OhAlgoritmo
//
//  Created by Samuel Alarcón on 01/07/26.
//

import SwiftUI

struct ScrollerView: View {

  @Binding var selectedValue: Int
  let dimension: AppDimension

  @State private var currentValue = 1
  @State private var dragOffset: CGFloat = 0

  private let step: CGFloat = 20

  private var range: ClosedRange<Int> {
    dimension.valueRange
  }

  var body: some View {
    VStack {
    Spacer()
        .frame(height: 100)
        
        
      Text("\(selectedValue)")
        .font(.system(size: 40))
        .fontWeight(.bold)

      Text(dimensionLabel)
        .font(.system(size: 10))
        .fontWeight(.ultraLight)
    }

    GeometryReader { geometry in
      let center = geometry.size.width / 2

      ForEach(
        range.lowerBound...range.upperBound,
        id: \.self
      ) { tick in
        let x =
          center + CGFloat(tick - currentValue) * step + dragOffset

        VStack {
          Spacer()

          RoundedRectangle(cornerRadius: 10)
            .fill(
              tick == selectedValue
                ? Color.primary
                : Color.gray
            )
            .frame(
              width:
                tick == selectedValue
                ? 3
                : 1,
              height:
                tick.isMultiple(of: 4)
                ? 20
                : 10
            )

          Text("\(tick)")
            .fontWeight(.light)
            .foregroundStyle(
              tick.isMultiple(of: 4) || range.lowerBound == range.upperBound
                ? Color.primary
                : Color.clear
            )
            .offset(y: 5)
        }
        .position(
          x: x,
          y: geometry.size.height / 5
        )
      }
    }
    .contentShape(Rectangle())
    .allowsHitTesting(dimension != .one)
    .gesture(scrollerGesture)
    .onAppear {
      synchronizeWithRange()
    }
    .onChange(of: dimension) { _, _ in
      synchronizeWithRange()
    }
    .accessibilityValue(
      dimension == .one
        ? "Dimension 1 has one point"
        : "\(selectedValue) points"
    )
  }

  private var dimensionLabel: String {
    dimension.label(for: selectedValue)
  }

  private var scrollerGesture: some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { gesture in
        guard range.lowerBound != range.upperBound else {
          return
        }

        let rawOffset = gesture.translation.width
        let offsetSteps = rawOffset / step
        var projected =
          CGFloat(currentValue) - offsetSteps
        let lower = CGFloat(range.lowerBound)
        let upper = CGFloat(range.upperBound)

        if projected < lower {
          let overshoot = lower - projected
          projected =
            lower - log(overshoot + 1) * 2

        } else if projected > upper {
          let overshoot = projected - upper
          projected =
            upper + log(overshoot + 1) * 2
        }

        dragOffset =
          (CGFloat(currentValue) - projected)
          * step

        let rounded = Int(projected.rounded())
        selectedValue = rounded.clamped(to: range)
      }
      .onEnded { gesture in
        guard range.lowerBound != range.upperBound else {
          return
        }

        let offsetSteps =
          gesture.translation.width / step
        let projected =
          CGFloat(currentValue) - offsetSteps
        let rounded = Int(projected.rounded())
        let finalValue =
          rounded.clamped(to: range)

        withAnimation(.spring()) {
          currentValue = finalValue
          selectedValue = finalValue
          dragOffset = 0
        }
      }
  }

  private func synchronizeWithRange() {
    let adjustedValue =
      selectedValue.clamped(to: range)

    selectedValue = adjustedValue
    currentValue = adjustedValue
    dragOffset = 0
  }
}

#Preview {
  ScrollView {
    VStack {
      ScrollerView(
        selectedValue: .constant(1),
        dimension: .one
      )
      .padding(.vertical)
    }
  }
}
