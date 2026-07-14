import SwiftUI

struct GridCounterMark: View {
  let value: Int
  let sideLength: Int

  var body: some View {
    if sideLength <= 13 {
      Text("\(value)")
        .foregroundStyle(.white)
    } else {
      let isBigDot = value.isMultiple(of: 4)
      Circle()
        .fill(.white.opacity(isBigDot ? 1 : 0.45))
        .frame(
          width: isBigDot ? 3 : 2,
          height: isBigDot ? 3 : 2
        )
    }
  }
}
