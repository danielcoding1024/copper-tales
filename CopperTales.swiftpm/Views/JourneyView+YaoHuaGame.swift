//
//  JourneyView+YaoHuaGame.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/16.
//
import SwiftUI
import SwiftData

extension JourneyView {
  func makeYaoHuaGameView(isLandscape: Bool, size: CGSize) -> some View {
    ZStack(alignment: .topTrailing) {
      ZStack {
        Image("SiGuaSiGameBg")
          .resizable()
          .clipShape(RoundedDialog(r: 12))
          .overlay(
            RoundedDialog(r: 12).stroke(Color.borderLight)
          )
          .shadow(radius: 2)
        
        HStack(spacing: 0) {
          makeSGSGameElementsView()
          
          makeSGSGameTableView(isLandscape: isLandscape, size: size)
            .zIndex(currentYaoHuaGameStep == 3 || currentYaoHuaGameStep == 6 ? 1 : 0)
        }
        .padding(20)
      }
      .padding(.horizontal, 20)
      
      VStack {
        makeBackIndicatorView()
         
        Spacer()
        
        makeSGSModelButton()
          .padding(.bottom, 10)
          .opacity(currentYaoHuaGameStep == 7 ? 1 : 0)
        
        makeReplayButton()
          .padding(.bottom, 20)
          .opacity(currentYaoHuaGameStep == 7 ? 1 : 0)
      }
      .padding(.top, 16)
      .padding(.trailing, 36)
      
    }
    .clipped()
  }
  
  func makeYaoHuaGameDialog() -> String {
    switch currentYaoHuaGameStep {
      case 1:
        return Self.yaoHuaGameDialogue1
      case 2:
        return Self.yaoHuaGameDialogue2
      case 3:
        return Self.yaoHuaGameDialogue2
      case 4:
        return Self.yaoHuaGameDialogue4
      case 5:
        return Self.yaoHuaGameDialogue5
      case 6:
        return Self.yaoHuaGameDialogue5
      case 7:
        guard let modelContainer = try? ModelContainer(for: CTAchievementModel.self) else {
          return ""
        }
        
        let modelContext = modelContainer.mainContext
        yaoHuaAch.first?.markAsFinished(in: modelContext)
        
        return Self.yaoHuaGameDialogue6
      default:
        return ""
    }
  }
  
  func makeGotoYaoHuaGameButton() -> some View {
    Button(action: {
      currentJourney = .yaohuaGame
    }, label: {
      ZStack {
        Image("ActionBtnBg")
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 300)
        
        Text("Make a cup of SiGuaSi")
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
  
  func makeSGSGameElementView(image: String, step: Int) -> some View {
    ZStack {
      CTSGSGameElementCard(currStep: $currentYaoHuaGameStep, image: image, step: step)
      
      if currentYaoHuaGameStep == step {
        VStack {
          Image(systemName: "hand.tap.fill")
            .font(.largeTitle)
          
          Text("Long Press")
            .font(.caption)
            .fontWeight(.semibold)
        }
        .foregroundStyle(Color.orange)
        .scaleEffect(breathAnimation ? 1.12 : 1.0) // Scale effect for breathing animation
        .opacity(breathAnimation ? 1.0 : 0.3)
        
        .onAppear() {
          withAnimation(Animation.easeInOut(duration: 1.55).repeatForever(autoreverses: true)) {
            
            breathAnimation.toggle()
          }
        }
      }
    }
    .onDrag {
      return NSItemProvider(object: image as NSString)
    }
    .disabled(currentYaoHuaGameStep != step)
  }
  
  @ViewBuilder
  func makeSGSGameElementsView() -> some View {
      VStack(spacing: 10) {
        makeSGSGameElementView(image: "EmptyGlass", step: 1)
        makeSGSGameElementView(image: "OrangeJuice", step: 2)
        makeSGSGameElementView(image: "OrangePulp", step: 4)
        makeSGSGameElementView(image: "Straw", step: 5)
      }
      .zIndex(currentYaoHuaGameStep == 3 || currentYaoHuaGameStep == 6 ? 0 : 1)
  }
  
  func makeSGSModelButton() -> some View {
    Button(action: {
      planeRequirement = .horizontal
      
      Task {
        await CTModel.siGuaSi.load()
        placementSettings.selectedModel = CTModel.siGuaSi
      }
      currentJourney = .yaohuaSGSModel
    }, label: {
      
      Image(systemName: "arkit")
        .foregroundStyle(Color.indicatorFg)
        .font(.system(size: 28))
        .padding(8)
        .frame(width: 52, height: 52)
        .background(RoundedRectangle(cornerRadius: 9).fill(Color.indicatorBg))
      
    })
  }
  
  func makeReplayButton() -> some View {
    Button(action: {
      currentYaoHuaGameStep = 1
    }, label: {
      Image(systemName: "gamecontroller.circle.fill")
        .foregroundStyle(Color.indicatorFg)
        .font(.system(size: 28))
        .padding(8)
        .frame(width: 52, height: 52)
        .background(RoundedRectangle(cornerRadius: 9).fill(Color.indicatorBg))
    })
  }
  
  func makeSGSGameTableView(isLandscape: Bool, size: CGSize) -> some View {
    ZStack {
      VStack(spacing: 0) {
        ZStack {
          Image("SIGuaSiStepLabelBg")
            .resizable()
            .frame(height: 80)
            .shadow(radius: 10)
          
          Text(makeYaoHuaGameDialog())
            .fontWeight(.semibold)
            .font(.headline)
            .fontDesign(.rounded)
            .foregroundStyle(Color.buttonTextLight)
            .padding(.horizontal, 20)
        }
        .padding(.horizontal, 20)
        .padding(.top, 64)
        
        Spacer()
        
        ZStack {
          Image("SiGuaSiMakingTable")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 512)
          
          CTSGSGameBowl(currStep: $currentYaoHuaGameStep)
            .frame(width: 280)
            .offset(x: 42, y: -290)
        }
        .offset(y: isLandscape ? 0 : 80)
        .padding(.bottom, 30)
      }
      .clipped()
      
      ZStack {
        RadialGradient(gradient: Color.radialGradientOrange, center: .center, startRadius: 52, endRadius: 500)
          .clipShape(RoundedRectangle(cornerRadius: 9))
        Text("Drag and drop here")
          .font(.largeTitle)
          .fontWeight(.black)
          .foregroundStyle(.orange)
      }
      .opacity(isTableAreaHighlighted ? 0.5 : 0)
      .animation(
        Animation.easeInOut(duration: 0.3),
        value: isTableAreaHighlighted
      )
    }
    .onDrop(of: [.text, .plainText], isTargeted: $isTableAreaHighlighted) { providers in
      handleDrop(providers)
      return true
    }
  }
  
  func handleDrop(_ providers: [NSItemProvider]) {
    providers.first?.loadItem(forTypeIdentifier: "public.text", options: nil) { (data, error) in
      if let data = data as? Data, let text = String(data: data, encoding: .utf8) {
        isTableAreaHighlighted = false
        switch text {
          case "EmptyGlass":
            currentYaoHuaGameStep = 2
            breathAnimation = false
          case "OrangeJuice":
            currentYaoHuaGameStep = 3
            breathAnimation = false
          case "OrangePulp":
            currentYaoHuaGameStep = 5
            breathAnimation = false
          case "Straw":
            currentYaoHuaGameStep = 6
            breathAnimation = false
          default:
            currentYaoHuaGameStep = 1
        }
      }
    }
  }
}

extension JourneyView {
  static let yaoHuaGameWelcome = "Welcome to this mini game. Please follow the instructions " +
    "on the left to make a cup of SiGuaSi drink."
  
  static let yaoHuaGameDialogue1 = "Step 1: Long press the empty cup icon and drag it into the ice bowl."
  
  static let yaoHuaGameDialogue2 = "Step 2: Similiarly, let's try to pour the orange juice into the cup."
  
  static let yaoHuaGameDialogue4 = "Step 3: Now, let's put the orange pulp on top of the juice."
  
  static let yaoHuaGameDialogue5 = "Step 4: Finally, let's insert the straw into the juice and stir it evenly."
  
  static let yaoHuaGameDialogue6 = "Congratulations! It's my favorite SiGuaSi drink! You've unlocked the " +
    "Bottoms Up Buff achievement."
  
  static let yaoHuaGameDialogue7 = "That's all about the story of YaoHua copper plate. You can go back " +
    "to the map and check out another story of ChunXi Grand Stage."
}

#Preview {
  @Previewable @State var currentJourney = Journey.yaohuaGame
  
  JourneyView(currentJourney: currentJourney)
    .environment(CTPlacementSettings())
}
