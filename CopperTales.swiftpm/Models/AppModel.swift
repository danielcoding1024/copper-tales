//
//  AppModel.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/28.
//

import Observation
import UIKit
import Combine

enum CurrentView: String {
  case welcome = "Welcome"
  case journey = "Journey"
  case profile = "Profile"
}

@Observable final class AppModel {
  static var shared = AppModel()
  
  var currView = CurrentView.welcome
  
  ///
  var isLandscape: Bool = UIDevice.current.orientation.isLandscape
  
  var clipFinished: Bool = false
  
  private var cancellable: AnyCancellable?
  
  init() {
    cancellable = NotificationCenter.default.publisher(
      for: UIDevice.orientationDidChangeNotification)
      .sink { [weak self] _ in
        let orientation = UIDevice.current.orientation
        self?.isLandscape = orientation == .landscapeLeft || orientation == .landscapeRight
      }
  }
}

extension AppModel {
  func jumpToWelcomeView() {
    currView = .welcome
  }
  
  func jumpToJourneyView() {
    currView = .journey
  }
  
  func jumpToProfileView() {
    currView = .profile
  }
}

extension AppModel {
  static let places: [CTPlace] = [
    CTPlace(
      imageName: "XinMingCinema",
      name: "XinMing", slogan: "Cinema",
      isOnLeft: true,
      offsetX: -0.065, offsetY: -0.04,
      isActive: false
    ),
    
    CTPlace(
      imageName: "XinXinNews",
      name: "XinXin", slogan: "NEWS AGENCY",
      isOnLeft: false,
      offsetX: 0.12, offsetY: -0.10,
      isActive: false
    ),
    
    CTPlace(
      imageName: "HuaShengShoe",
      name: "HuaSheng", slogan: "SHOE SHOP",
      isOnLeft: true,
      offsetX: -0.065, offsetY: -0.06,
      isActive: false
    ),
    
    CTPlace(
      imageName: "YueLaiTea",
      name: "YueLai", slogan: "TEA GARDEN",
      isOnLeft: false,
      offsetX: 0.15, offsetY: -0.04,
      isActive: false
    ),
    
    CTPlace(
      imageName: "ChunXiStage",
      name: "ChunXi", slogan: "GRAND STAGE",
      isOnLeft: true,
      offsetX: -0.11, offsetY: -0.1,
      isActive: true
    ),
    
    CTPlace(
      imageName: "YaoHuaDesert",
      name: "YaoHua", slogan: "PASTRY SHOP",
      isOnLeft: false,
      offsetX: 0.05, offsetY: -0.15,
      isActive: true
    ),
  ]
  
  static let notes = [
    CTNote(
      icon: "SwiftUIIcon",
      title: "SwiftUI",
      content: "The UI of CopperTales is built in SwiftUI."
    ),
    
    CTNote(
      icon: "SwiftDataIcon",
      title: "SwiftData",
      content: "The achievements are stored in SwiftData."
    ),
    
    CTNote(
      icon: "ARKitIcon",
      title: "ARKit",
      content: "All 3D USDZ models are positioned using ARKit."),
    
    CTNote(
      icon: "RealityKitIcon",
      title: "RealityKit",
      content: "All 3D USDZ models are rendered by RealityKit."),
    
    CTNote(
      icon: "BlenderIcon",
      title: "Blender",
      content: "All 3D models are built in Blender."),
    
    CTNote(
      icon: "RealityConverterIcon",
      title: "Reality Converter",
      content: "All 3D models are converted to USDZ by Reality Converter."),
    
    CTNote(
      icon: "ProcreateIcon",
      title: "Procreate",
      content: "All maps, avatars, and icons are drawn using Apple Pencil."
    )
  ]
}
