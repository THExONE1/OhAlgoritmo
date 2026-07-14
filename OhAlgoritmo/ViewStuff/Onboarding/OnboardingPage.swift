import SwiftUI

struct OnboardingPage: Identifiable {
  let id: Int
  let eyebrow: String
  let title: String
  let symbol: String
  let explanation: String
  let details: [String]

  static let appPages: [OnboardingPage] = [
    OnboardingPage(
      id: 0,
      eyebrow: "FIRST BOOT",
      title: "SEE THE ALGORITHM",
      symbol: "point.3.connected.trianglepath.dotted",
      explanation:
        "Oh Algoritmo turns invisible decisions into motion. Every comparison, discarded value, and swap becomes something you can see.",
      details: [
        "Choose a point or generate values.",
        "Select an algorithm from the menu.",
        "Press play, pause the process, or reset it.",
      ]
    ),
    OnboardingPage(
      id: 1,
      eyebrow: "CONTROLS",
      title: "YOU CONTROL THE EXPERIMENT",
      symbol: "slider.horizontal.3",
      explanation:
        "The controls change the visualization without changing what the algorithm means.",
      details: [
        "Scroller — controls the amount of data.",
        "Speed — left is slower; right reaches 3× speed.",
        "Dot color — changes the dataset's visual identity.",
        "Dimension pad — move through 1 → 2 → 3 → 4 in order.",
      ]
    ),
    OnboardingPage(
      id: 2,
      eyebrow: "DIMENSION 1",
      title: "A SINGLE POINT",
      symbol: "circle.fill",
      explanation:
        "The first mode removes every distraction. One point represents one value, so Linear Search has exactly one place to inspect.",
      details: [
        "No direction or ordering is needed.",
        "It demonstrates the smallest possible search space.",
      ]
    ),
    OnboardingPage(
      id: 3,
      eyebrow: "DIMENSION 2",
      title: "A LINEAR ARRAY",
      symbol: "ellipsis",
      explanation:
        "Adding one direction creates a line. Each point has a position before or after another point, matching a one-dimensional array.",
      details: [
        "Linear Search walks through the line.",
        "Binary Search repeatedly discards one ordered half.",
      ]
    ),
    OnboardingPage(
      id: 4,
      eyebrow: "DIMENSION 3",
      title: "A PLANE OF DATA",
      symbol: "square.grid.3x3.fill",
      explanation:
        "A second direction creates an X–Y grid. Searches flatten the coordinates into an ordered path, while sorting turns values into column heights.",
      details: [
        "X and Y identify every point.",
        "Column height makes swaps and ordering visible.",
      ]
    ),
    OnboardingPage(
      id: 5,
      eyebrow: "DIMENSION 4",
      title: "DEPTH ENTERS THE SYSTEM",
      symbol: "cube.transparent.fill",
      explanation:
        "The fourth stage adds visible depth. Search algorithms move through an X–Y–Z cube; sorting creates an independent column at every X–Z position and uses Y as height.",
      details: [
        "Rotate the structure to understand its depth.",
        "The X–Z floor is flattened internally so it can be sorted.",
        "The three-attempt glitch signals the jump into the most complex mode.",
      ]
    ),
  ]
}
