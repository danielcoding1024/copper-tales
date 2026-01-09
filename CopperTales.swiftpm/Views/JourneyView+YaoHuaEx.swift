//
//  JourneyView+YaoHuaEx.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/12.
//

import SwiftUI

// All YaoHua related attributes and methods
extension JourneyView {
  func makeYaoHuaView(isLandscape: Bool) -> some View {
    makeBoardAndPinView(
      bgName: "YaoHuaPlate",
      model: CTPlaceModel.yaohua,
      pinName: "YaoHuaPin",
      action: {
        withAnimation(.easeInOut(duration: 0.5)) {
          currentJourney = .yaohuaAR
        }
        
        planeRequirement = .horizontal
        Task {
          await CTModel.yaoHuaPlate.load()
          placementSettings.selectedModel = CTModel.yaoHuaPlate
        }
      } // Go to the YaoHua AR view
    )
  }
}

extension JourneyView {
  static let yaoHuaDialogue = "Do you notice the big copper plate " +
    "on the ground? It's at the entrance of YaoHua. " +
    "First, let's bring it in front of you with the help of AR."
  
  static let yaoHuaARDialogue = "Now, use your device's camera " +
    "to find a horizontal plane. We will place the copper plate on that " +
    "surface."
  
  static let yaoHuaARDialogue1 = "This is what it looks like " +
    "on ChunXi road. Cool, isn't it?. Next, let's watch a clip " +
    "in AR to check out one of my favorite drink here. It's called SiGuaSi."
  
  static let yaoHuaARDialogue2 = "Now, use your device's camera to find " +
    "a vertical plane. We will hang a TV and play the clip."
  
  static let yaoHuaARDialogue3 = "Looks pretty cool, right? Finally, let's make " +
    "a cup of SiGuaSi together!"
}
