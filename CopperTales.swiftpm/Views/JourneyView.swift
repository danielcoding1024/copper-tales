//
//  ChunxiMapView.swift
//  ChopperTales
//
//  Created by bx11 on 2024/10/28.
//

import SwiftUI
import RealityKit
import ARKit
import SwiftData

enum Journey: Equatable {
  case general
  case yaohua
  case yaohuaAR
  case yaohuaARVideoPrep
  case yaohuaARVideo
  case yaohuaClipPlaying
  case yaohuaGamePrep
  case yaohuaGame
  case yaohuaSGSModel
  case yaohuaStoryFinished
  
  case chunxi
  case chunxiAR
  case chunxiARVideoPrep
  case chunxiARVideo
  case chunxiClipPlaying
  case chunxiGamePrep
  case chunxiGame
}

struct JourneyView: View {
  @Environment(CTPlacementSettings.self) var placementSettings
  
  @Query(filter: #Predicate<CTAchievementModel> { ach in
    ach.image == "YaoHuaAchievement"
  }) var yaoHuaAch: [CTAchievementModel]
  
  @Query(filter: #Predicate<CTAchievementModel> { ach in
    ach.image == "ChunXiAchievement"
  }) var chunXiAch: [CTAchievementModel]
  
  @State var scrollPosition = CTScrollPosition.bottom
  @State var places = AppModel.places
  @State var currentJourney = Journey.general
  
  @State var planeRequirement: ARPlaneAnchor.Alignment = .horizontal
  @State var modelEntity: ModelEntity?
  
  @State var currentYaoHuaGameStep = 1
  
  @State var breathAnimation = false
  @State var isTableAreaHighlighted: Bool = false
  
  @State var currHero = Hero.guanYu
  @State var isFacialReady = false
  @State var currTrackingMode = ARMode.world {
    didSet {
      placementSettings.switchTrackingMode(to: currTrackingMode)
    }
  }
  
  @State var faceChangingAnimation = false
  
  private func reset() {
    breathAnimation = false
    isTableAreaHighlighted = false
    
    currentJourney = .general
    planeRequirement = .horizontal
    currTrackingMode = .world
    currentYaoHuaGameStep = 1
    placementSettings.currentChunXiGameStep = 1
    placementSettings.player?.pause()
    placementSettings.player?.seek(to: .zero)
  }
  
  private var scrollPositionText: String {
    switch scrollPosition {
    case .top:
      return "Top"
    case .middle(let direction):
      return direction == .up ? "Middle (Scrolling Up)" : "Middle (Scrolling Down)"
    case .bottom:
      return "Bottom"
    }
  }
  
  private var isOnHorizontalPlane: Bool {
    if let currPlane = placementSettings.currentPlane {
      return planeRequirement == .horizontal && currPlane == .horizontal
    }
    else {
      return false
    }
    
  }
  
  private var isOnVerticalPlane: Bool {
    if let currPlane = placementSettings.currentPlane {
      return planeRequirement == .vertical && currPlane == .vertical
    }
    else {
      return false
    }
  }
  
  var body: some View {
    GeometryReader { proxy in
      if proxy.size.width >= proxy.size.height {
        HStack(spacing: 0) {
          makePlaceView(isLandscape: true, size: proxy.size)
            .frame(width: proxy.size.width * 0.6)
            
          makeInfoView(hPadding: 30)
            .frame(maxWidth: .infinity)
        }
      }
      else {
        VStack(spacing: 0) {
          makePlaceView(isLandscape: false, size: proxy.size)
            .frame(height: proxy.size.height * 0.6)
          
          makeInfoView(hPadding: 50)
        }
      }
    }
    .onChange(of: AppModel.shared.clipFinished, { _, newValue in
      if newValue {
//        if currentJourney == .yaohuaClipPlaying {
//          currentJourney = .yaohuaGamePrep
//        }
//        else if currentJourney == .chunxiClipPlaying {
//          currentJourney = .chunxiGamePrep
//        }
      }
    })
  }
  
  ///
  @ViewBuilder
  func makePlaceView(isLandscape: Bool, size: CGSize) -> some View {
    switch currentJourney {
      case .general:
        makeMapView(isLandscape: isLandscape, size: size).transition(.opacity)
      case .yaohua:
        makeYaoHuaView(isLandscape: isLandscape).transition(.opacity)
      case .yaohuaAR, .yaohuaARVideoPrep, .yaohuaARVideo,
          .yaohuaClipPlaying, .yaohuaGamePrep,
          .yaohuaSGSModel, .yaohuaStoryFinished,
          .chunxiAR, .chunxiARVideoPrep, .chunxiARVideo,
          .chunxiClipPlaying, .chunxiGamePrep, .chunxiGame:
        makePlaceARView(isLandscape: isLandscape).transition(.opacity).onDisappear { print("Dissappear!!!") }
      case .yaohuaGame:
        makeYaoHuaGameView(isLandscape: isLandscape, size: size).transition(.opacity)
      case .chunxi:
        makeChunXiView().transition(.opacity)
    }
  }
  
  func makeMapView(isLandscape: Bool, size: CGSize) -> some View {
    VStack(spacing: 0) {
      ZStack(alignment: .trailing) {
        CTBounceDisabledScrollView(scrollPosition: $scrollPosition) {
          VStack(spacing: 0) {
            ForEach(places, id: \.self) { place in
              makeMapClipView(place: place, size: size)
            }
          }
        }
        .border(Color.borderDeep, width: 2)
        .shadow(radius: 1)
        .padding(.horizontal, isLandscape ? 20 : 22)
        
        VStack(spacing: 0) {
          Spacer()
          makeMapDirectionInidicatorView(pos: scrollPosition)
            .padding(.bottom, 16)
            .padding(.horizontal, isLandscape ? 30 : 36)
        }
      }
      
      Image("ScrollBar")
        .resizable()
        .frame(height: 30)
        .offset(y: -4)
    }
  }
  
  func makeInfoView(hPadding: CGFloat = 5) -> some View {
    VStack(alignment: .leading) {
      Spacer()
      makeChraracterView(hPadding: hPadding)
      Spacer()
    }
  }
}

/// Helper methods
extension JourneyView {
  func makeChraracterView(hPadding: CGFloat) -> some View {
    ZStack {
      Image("BigCircle")
        .resizable()
        .aspectRatio(contentMode: .fit)
        .frame(height: 400)
      
      VStack(spacing: 0) {
        Image("Protagnist")
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(height: 252)
        
        Dialog(content: .constant(dialogContent), padding: 0)
          .padding(.horizontal, hPadding)
      }
    }
  }
  
  @ViewBuilder
  func makeMapDirectionInidicatorView(pos: CTScrollPosition) -> some View {
    switch pos {
      case .top:
        Image(systemName: "arcade.stick.and.arrow.down")
          .font(.system(size: 22))
          .bold()
          .foregroundStyle(Color.indicatorFg)
          .padding(8)
          .background(RoundedRectangle(cornerRadius: 9).fill(Color.indicatorBg))
          .opacity(0.8)
      case .middle(_):
        Image(systemName: "arcade.stick.and.arrow.up.and.arrow.down")
          .font(.system(size: 22))
          .bold()
          .foregroundStyle(Color.indicatorFg)
          .padding(8)
          .background(RoundedRectangle(cornerRadius: 9).fill(Color.indicatorBg))
          .opacity(0.8)
      case .bottom:
        Image(systemName: "arcade.stick.and.arrow.up")
          .font(.system(size: 22))
          .bold()
          .foregroundStyle(Color.indicatorFg)
          .padding(8)
          .background(RoundedRectangle(cornerRadius: 9).fill(Color.indicatorBg))
          .opacity(0.8)
    }
  }
  
  func makeMapClipView(place: CTPlace, size: CGSize) -> some View {
    ZStack {
      Image(place.imageName)
        .resizable()
        .aspectRatio(contentMode: .fit)
      
      if place.isActive {
        CTPlaceButton(
          placeName: place.name, placeSlogan: place.slogan, isOnLeft: place.isOnLeft
        ) {
          if place.name == "YaoHua" {
            withAnimation(.easeInOut(duration: 0.5)) {
              currentJourney = .yaohua
            }
            
          }
          else if place.name == "ChunXi" {
            withAnimation(.easeInOut(duration: 0.5)) {
              currentJourney = .chunxi
            }
          }
        }
        .opacity(0.9)
        .offset(x: place.offsetX * size.width, y: place.offsetY * size.height)
      }
    } // End of ZStack
  }
  
  func makeBackIndicatorView() -> some View {
    Button(action: {
      withAnimation(.easeInOut(duration: 0.5)) {
        reset()
      }
    }, label: {
      Image(systemName: "xmark.circle.fill")
        .font(.system(size: 22))
        .bold()
        .foregroundStyle(Color.indicatorFg)
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 9).fill(Color.indicatorBg))
    })
  }
  
  func makeMapPinView(imgName: String) -> some View {
    return Group {
      Image(imgName)
        .resizable()
        .aspectRatio(contentMode: .fit)
        .frame(width: 118)
        .shadow(radius: 2)
      
      Ellipse()
        .fill(Color.black.opacity(0.3))
        .frame(width: 20, height: 10)
        .blur(radius: 0.5)
    }
  }
}

extension JourneyView {
  func makeBoardAndPinView(
    bgName: String, model: CTPlaceModel,
    pinName: String, action: @escaping () -> Void) -> some View {
    ZStack(alignment: .topTrailing) {
      ZStack {
        Image(bgName)
          .resizable()
          .clipShape(RoundedDialog(r: 12))
          .overlay(
            RoundedDialog(r: 12).stroke(Color.borderLight)
          )
          .shadow(radius: 2)
        
        VStack(spacing: 0) {
          CTPlaceBoard(
            model: model,
            action: action
          )
          .padding(.bottom, 40)
          
          makeMapPinView(imgName: pinName)
        }
      }
      .padding(.horizontal, 20)
      
      makeBackIndicatorView()
        .padding(.top, 16)
        .padding(.trailing, 36)
    }
  }
  
  func makePlaceARView(isLandscape: Bool) -> some View {
    ZStack(alignment: .topTrailing) {
      ZStack(alignment: .bottom) {
        CTARViewContainer(currentTrackingMode: $currTrackingMode, currentJourney: $currentJourney)
          .clipShape(RoundedDialog(r: 12))
          .overlay(
            RoundedDialog(r: 12).stroke(Color.borderLight)
          )
          .shadow(radius: 2)
        
        if currentJourney == .yaohuaAR || currentJourney == .chunxiAR {
          makePlaceBoardButton()
        }
        
        if currentJourney == .yaohuaARVideoPrep || currentJourney == .chunxiARVideoPrep {
          makeGoToARVideoButton()
        }
        
        if currentJourney == .yaohuaARVideo || currentJourney == .chunxiARVideo {
          makePlayStoryButton()
        }
        
        if currentJourney == .yaohuaClipPlaying || currentJourney == .chunxiClipPlaying {
          makeClipPlayingButton()
        }
        
        if currentJourney == .yaohuaGamePrep {
          makeGotoYaoHuaGameButton()
        }
        
        if currentJourney == .yaohuaSGSModel {
          makePlaceSGSModelButton()
        }
        
        if currentJourney == .yaohuaStoryFinished {
          makeGoBackToMapButton()
        }
        
        if currentJourney == .chunxiGamePrep {
          makeGotoChunXiGameButton()
        }
        
        if currentJourney == .chunxiGame {
          makeChunXiGameAROverlay()
            .clipShape(RoundedDialog(r: 12))
            
        }
      }
      
      makeBackIndicatorView()
        .padding(.top, 16)
        .padding(.trailing, 16)
    }
    .padding(.horizontal, isLandscape ? 20 : 22)
    
  }
  
  func makePlaceBoardButton() -> some View {
    Button(action: {
      if isOnHorizontalPlane {
        placementSettings.confirmedModel = placementSettings.selectedModel
        placementSettings.selectedModel = nil
        
        withAnimation(.easeInOut(duration: 1)) {
          if currentJourney == .chunxiAR {
            currentJourney = .chunxiARVideoPrep
          }
          else {
            currentJourney = .yaohuaARVideoPrep
          }
        }
        
      }
    }, label: {
      ZStack {
        if isOnHorizontalPlane {
          Image("ActionBtnBg")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Place the board model")
        }
        else {
          Image("ActionBtnBgDisabled")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Find a horizontal plane")
        }
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
  
  func makeGoToARVideoButton() -> some View {
    Button(action: {
      planeRequirement = .vertical
      
      if currentJourney == .yaohuaARVideoPrep {
        CTModel.yaoHuaIntro.loadVideo()
        placementSettings.selectedModel = CTModel.yaoHuaIntro
        
        currentJourney = .yaohuaARVideo
      }
      else {
        CTModel.chunXiIntro.loadVideo()
        placementSettings.selectedModel = CTModel.chunXiIntro
        currentJourney = .chunxiARVideo
      }
    }, label: {
      ZStack {
        Image("ActionBtnBg")
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 300)
        
        Text("Play a clip in AR")
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
  
  func makePlayStoryButton() -> some View {
    Button(action: {
      if isOnVerticalPlane {
        placementSettings.confirmedModel = placementSettings.selectedModel
        placementSettings.selectedModel = nil
        
        if currentJourney == .yaohuaARVideo {
          currentJourney = .yaohuaClipPlaying
        }
        else {
          currentJourney = .chunxiClipPlaying
        }
      }
    }, label: {
      ZStack {
        if isOnVerticalPlane {
          Image("ActionBtnBg")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Hang the TV here")
        }
        else {
          Image("ActionBtnBgDisabled")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Find a vertical plane")
        }
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
  
  func makeClipPlayingButton() -> some View {
    Button(action: {
      
    }, label: {
      ZStack {
        Image("ActionBtnBgDisabled")
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 300)
        
        Text("The clip is playing...")
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
  
  func makePlaceSGSModelButton() -> some View {
    Button(action: {
      if isOnHorizontalPlane {
        placementSettings.confirmedModel = placementSettings.selectedModel
        placementSettings.selectedModel = nil
        currentJourney = .yaohuaStoryFinished
      }
    }, label: {
      ZStack {
        if isOnHorizontalPlane {
          Image("ActionBtnBg")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Place the SiGuaSi model")
        }
        else {
          Image("ActionBtnBgDisabled")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Find a horizontal plane")
        }
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
  
  func makeGoBackToMapButton() -> some View {
    Button(action: {
      reset()
    }, label: {
      ZStack {
        if isOnHorizontalPlane {
          Image("ActionBtnBg")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Back to the map")
        }
      }
      .foregroundStyle(Color.buttonTextLight)
    })
    .padding(.bottom, 20)
  }
}

extension JourneyView {
  var dialogContent: String {
    switch currentJourney {
      case .general:
        return Self.dialogue1
      case .yaohua:
        return Self.yaoHuaDialogue
      case .yaohuaAR:
        return Self.yaoHuaARDialogue
      case .yaohuaARVideoPrep:
        return Self.yaoHuaARDialogue1
      case .yaohuaARVideo:
        return Self.yaoHuaARDialogue2
      case .yaohuaClipPlaying:
        return Self.yaoHuaARDialogue2
      case .yaohuaGamePrep:
        return Self.yaoHuaARDialogue3
      case .yaohuaGame:
        return Self.yaoHuaGameWelcome
      case .yaohuaSGSModel:
        return Self.yaoHuaGameDialogue6
      case .yaohuaStoryFinished:
        return Self.yaoHuaGameDialogue7
      case .chunxi:
        return Self.chunxiDialogue
      case .chunxiAR:
        return Self.chunXiARDialogue
      case .chunxiARVideoPrep:
        return Self.chunXiARDialogue1
      case .chunxiARVideo:
        return Self.chunXiARDialogue2
      case .chunxiClipPlaying:
        return Self.chunXiARDialogue2
      case .chunxiGamePrep:
        return Self.chunXiARDialogue3
      case .chunxiGame:
        return Self.chunxiGameDialogue1
    }
  }
  
  static let dialogue1 = "This is a sketched map of ChunXi road. " +
    "There used to be several famous places. " +
    "I marked the two that I like the most. " +
    "You can press the labels on the map to enjoy their stories."
}

#Preview {
  JourneyView()
}
