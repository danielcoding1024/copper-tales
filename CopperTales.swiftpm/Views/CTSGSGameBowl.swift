//
//  CTSGSGameBowl.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/13.
//

import SwiftUI

struct CTSGSGameBowl: View {
  @Binding var currStep: Int
  
  @State var currentJuiceFrame: Int = 1
  @State var juiceTimer: Timer?
  
  @State var currentStrawFrame: Int = 1
  @State var strawTimer: Timer?
  
  
  // step 1: Empty bowl
  // step 2: Empty glass
  // step 3: Puring juice animation
  // step 4: Full juice
  // step 5: Orange pulp
  // step 6: Stiring juice animation
  // step 7: Finish
  var body: some View {
    if currStep == 1 {
      Image("SIGuaSiEmtpyBowl")
        .resizable()
        .aspectRatio(contentMode: .fit)
    }
    else if currStep == 2 {
      Image("SIGuaSiEmtpyGlass")
        .resizable()
        .aspectRatio(contentMode: .fit)
    }
    else if currStep == 3 {
      pourJuiceAnimation()
    }
    else if currStep == 4 {
      Image("SIGuaSiJuiceFull")
        .resizable()
        .aspectRatio(contentMode: .fit)
    }
    else if currStep == 5 {
      Image("SIGuaSiJuiceFullWithOrange")
        .resizable()
        .aspectRatio(contentMode: .fit)
    }
    else if currStep == 6 {
      stirJuiceAnimation()
    }
    else if currStep == 7 {
      Image("SIGuaSiJuiceFullWithStraw14")
        .resizable()
        .aspectRatio(contentMode: .fit)
    }
  }
  
  @ViewBuilder
  func pourJuiceAnimation() -> some View {
    let totalFrames = 7
    let frameDuration = 0.2 // Duration for each frame in seconds
    
    if (currentJuiceFrame <= totalFrames) {
      Image("SIGuaSiJuice\(currentJuiceFrame)")
        .resizable()
        .scaledToFit()
        .onAppear {
          juiceTimer = Timer.scheduledTimer(
            withTimeInterval: frameDuration, repeats: true) { timer in
            if currentJuiceFrame <= totalFrames {
              currentJuiceFrame += 1
            }
          }
        }
        .onDisappear {
          Logger.log("Pouring juice animation timer stopped.")
          currStep += 1
          currentJuiceFrame = 1
          juiceTimer?.invalidate()
        }
    }
    else {
      Image("SIGuaSiJuiceFull")
        .resizable()
        .aspectRatio(contentMode: .fit)
    }
    
  }
  
  @ViewBuilder
  func stirJuiceAnimation() -> some View {
    let totalFrames = 14
    let frameDuration = 0.2
    
    if currentStrawFrame <= totalFrames {
      Image("SIGuaSiJuiceFullWithStraw\(currentStrawFrame)")
        .resizable()
        .scaledToFit()
        .onAppear {
          strawTimer = Timer.scheduledTimer(
            withTimeInterval: frameDuration, repeats: true) { timer in
            if currentStrawFrame <= totalFrames {
              currentStrawFrame += 1
            }
          }
        }
        .onDisappear {
          Logger.log("Stiring juice animation timer stopped.")
          currStep += 1
          currentStrawFrame = 1
          strawTimer?.invalidate()
        }
    }
    else {
      Image("SIGuaSiJuiceFullWithStraw14")
        .resizable()
        .aspectRatio(contentMode: .fit)
    }
  }
}

#Preview {
  @Previewable @State var currStep: Int = 1
  @Previewable @State var currentJuiceFrame: Int = 1
  @Previewable @State var currentStrawFrame: Int = 1
  VStack {
    Spacer()
    

    
    ZStack {
      Image("SiGuaSiMakingTable")
        .resizable()
        .aspectRatio(contentMode: .fit)
        .frame(width: 512)
      
      CTSGSGameBowl(currStep: $currStep)
        .frame(width: 280)
        .offset(x: 42, y: -290)
      
    }
    
    Button(action: {
      currStep += 1
    }) {
      Text("Increase")
    }
    
    Button(action: {
      currStep = 1
      currentJuiceFrame = 1
      currentStrawFrame = 1
    }) {
      Text("Reset")
    }
  }
  
  
}
