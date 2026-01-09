//
//  JourneyView+ChunXiEx.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/18.
//

import SwiftUI

extension JourneyView {
  func makeChunXiView() -> some View {
    makeBoardAndPinView(
      bgName: "ChunXiPlate",
      model: CTPlaceModel.chunxi,
      pinName: "ChunXiPin",
      action: {
        withAnimation(.easeInOut(duration: 0.5)) {
          currentJourney = .chunxiAR
        }
        planeRequirement = .horizontal
        
        Task {
          await CTModel.chunXiPlate.load()
          placementSettings.selectedModel = CTModel.chunXiPlate
        }
      }
    )
  }
}

extension JourneyView {
  static let chunxiDialogue = "Do you notice the big copper plate " +
    "on the ground? It's the place where ChunXi grand stage used be. " +
    "First, let's bring it in front of you with the help of AR."
  
  static let chunXiARDialogue = "Now, use your device's camera " +
    "to find a horizontal plane. We will place the copper plate on that " +
    "surface."
  
  static let chunXiARDialogue1 = "This is what it looks like " +
    "on ChunXi road. It's a shame that the Grand Stage is no longer here. " +
    "Next, let's watch a clip in AR to check out the performance that impressed " +
    "me the most."
  
  static let chunXiARDialogue2 = "Use your device's camera to find " +
    "a vertical plane. We will hang a TV and play the clip."
  
  static let chunXiARDialogue3 = "It looks interesting, doesn't? Finally, let's " +
    "experience this fast face changing art in AR ourselves."
}
