//
//  JourneyView+ChunXiGame.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/19.
//

import SwiftUI
import SwiftData

extension JourneyView {
  func makeGotoChunXiGameButton() -> some View {
    Button(action: {
      currentJourney = .chunxiGame
      currTrackingMode = .face
    }, label: {
      ZStack {
        Image("ActionBtnBg")
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 300)
        
        Text("Try face changing in AR")
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
  
  func makeHeadPromotion(label: String, icon: String, size: CGSize, direction: Int) -> some View {
    ZStack {
//      Rectangle()
//        .fill(direction == 1 ? Color.linearGradientOC03 : Color.linearGradientCO03)
      
      VStack {
        Image(systemName: icon)
          .foregroundStyle(Color.white)
          .font(.title)
        
        Text(label)
          .foregroundStyle(Color.white)
          .font(.headline)
      }
      
    }
    .frame(width: size.width / 2, height: size.height)
//    .border(.red, width: 2)
  }
  
  
  func makeChunXiGameAROverlay() -> some View {
    GeometryReader { proxy in
      ZStack(alignment: .bottom) {
        HStack(spacing: 0) {
          if placementSettings.currentChunXiGameStep == 1 {
            makeHeadPromotion(
              label: "Turn your head to the left",
              icon: "chevron.left.chevron.left.dotted",
              size: proxy.size,
              direction: 1
            )
            Spacer()
          }
          else if placementSettings.currentChunXiGameStep == 2 {
            Spacer()
            makeHeadPromotion(
              label: "Turn your head to the right",
              icon: "chevron.right.dotted.chevron.right",
              size: proxy.size,
              direction: 2
            )
          }
          else {
            makeHeadPromotion(
              label: "",
              icon: "chevron.left.chevron.left.dotted",
              size: proxy.size,
              direction: 1
            )
            
            makeHeadPromotion(
              label: "",
              icon: "chevron.right.dotted.chevron.right",
              size: proxy.size,
              direction: 2
            )
          }
        }
        .scaleEffect(faceChangingAnimation ? 1.12 : 1.0) // Scale effect for breathing animation
        .opacity(faceChangingAnimation ? 1.0 : 0.3)
        
        .onAppear() {
          withAnimation(Animation.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
            faceChangingAnimation.toggle()
          }
        }
        
        ZStack {
          Image("SIGuaSiStepLabelBg")
            .resizable()
            .frame(height: 80)
            .shadow(radius: 10)
          
          Text(makeChunXiGameDialog())
            .fontWeight(.semibold)
            .font(.headline)
            .fontDesign(.rounded)
            .foregroundStyle(Color.buttonTextLight)
            .padding(.horizontal, 20)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
      }
    }
  }
  
  func makeChunXiGameDialog() -> String {
    switch placementSettings.currentChunXiGameStep {
      case 1:
        return Self.chunxiGameDialogue2
      case 2:
        return Self.chunxiGameDialogue3
      case 3:
        guard let modelContainer = try? ModelContainer(for: CTAchievementModel.self) else {
          return ""
        }
        
        let modelContext = modelContainer.mainContext
        chunXiAch.first?.markAsFinished(in: modelContext)
        
        return Self.chunxiGameDialogue4
      default:
        return Self.chunxiGameDialogue1
    }
  }
}

extension JourneyView {
  static let chunxiGameDialogue1 = "Welcome to this face changing mini AR game. Do you see the face mask? " +
    "Please follow the instructions in the camera to experience the face changing performance."
  
  static let chunxiGameDialogue2 = "This is the face mask of Bao Zheng. Now Turn your head to the left, " +
    "and then turn back when you hear a \"Ding\" sound."
  
  static let chunxiGameDialogue3 = "That’s it! You just performed a face changing, just like how actors do " +
    "it on stage! Now, give it a try the other way, turn your head to the right and do the same move!"
  
  static let chunxiGameDialogue4 = "Congratulations! You have tried all face masks and unlocked the " +
    "Master of Masquerade achievement in this game. I hope you'll enjoy it."
}
