//
//  CTModel.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/27.
//

import RealityKit
import Foundation
import AVFoundation
import SceneKit

enum CTModelCategory {
  case object
  case video
}

class CTModel: Entity {
  let scale: Float
  let category: CTModelCategory
  var player: AVPlayer?
  var modelEntity: ModelEntity?
  
  init(name: String,
       scale: Float = 0.1,
       category: CTModelCategory = .object,
       player: AVPlayer? = nil,
       modelEntity: ModelEntity? = nil) {
    
    self.scale = scale
    self.category = category
    
    super.init()
    self.name = name
    
    self.player = player
    self.modelEntity = modelEntity
  }
  
  deinit {
    if player != nil {
      // Unsubscribed the event to avoid potential memory leaks
      NotificationCenter.default.removeObserver(
        self, name: AVPlayerItem.didPlayToEndTimeNotification, object: nil
      )
    }
  }
  
  @MainActor @preconcurrency required init() {
    fatalError("init() has not been implemented")
  }
  
  func load() async {
    guard let entity = try? await ModelEntity(named: name) else {
      Logger.log("Cannot load model entity for \(name).", level: .error)
      return
    }
    
    modelEntity = entity
    
    Task { @MainActor in
      modelEntity?.setScale(scale)
    }
    
    Logger.log("ModelEntity for \(name) has been loaded.")
  }
  
  func loadVideo() {
    if let videoUrl = Bundle.main.url(forResource: name, withExtension: "mp4") {
      player = AVPlayer(url: videoUrl)
      player?.actionAtItemEnd = .pause
      
      if let player = player {
        let videoMaterial = VideoMaterial(avPlayer: player)
        
        let frameMesh = MeshResource.generateBox(size: Self.frameDimensions)
        let frameMat = SimpleMaterial(color: .darkGray, roughness: 0.4, isMetallic: true)
        let frameEntity = ModelEntity(mesh: frameMesh, materials: [frameMat])
        
        let screenMesh = MeshResource.generatePlane(width: Self.screenDimensions.x, height: Self.screenDimensions.y)
        _ = SimpleMaterial(color: .white, roughness: 0.2, isMetallic: false)
        let screenEntityFront = ModelEntity(mesh: screenMesh, materials: [videoMaterial])
        let screenEntityBack = ModelEntity(mesh: screenMesh, materials: [frameMat])
        screenEntityBack.transform = Transform(scale: [1, -1, 1])
        
        let screenEntity = ModelEntity()
        screenEntity.name = "tvScreen"
        screenEntity.setPosition(Self.screenPosition, relativeTo: frameEntity)
        
        screenEntity.addChild(screenEntityFront)
        screenEntity.addChild(screenEntityBack)
        frameEntity.addChild(screenEntity)
        
        let textMesh = MeshResource.generateText(
            "ChopperTales",
            extrusionDepth: 0.002,
            font: .systemFont(ofSize: 0.01),
            containerFrame: .zero,
            alignment: .center,
            lineBreakMode: .byWordWrapping
        )
        
        var textMaterialPBR = PhysicallyBasedMaterial()
        textMaterialPBR.baseColor.tint = .white
        textMaterialPBR.roughness = PhysicallyBasedMaterial.Roughness(floatLiteral: 0.4)
        textMaterialPBR.metallic = PhysicallyBasedMaterial.Metallic(floatLiteral: 1.0)
        
        let textEntity = ModelEntity(mesh: textMesh, materials: [textMaterialPBR])
        
        // Position the text above the housingEntity
        textEntity.setPosition(Self.brandPosition, relativeTo: frameEntity)
        frameEntity.addChild(textEntity)
        
        modelEntity = frameEntity
        modelEntity?.setScale(scale)
      }
    }
  }
  
  func playVideo() {
    if let player = player {
      player.play()
    }
  }
  
  func stopVideo() {
    player?.pause()
    player?.seek(to: .zero)
  }
}

extension ModelEntity {
  func setScale(_ scale: Float) {
    self.scale *= scale
  }
  
  func setName(_ name: String) {
    self.name = name
  }
}

extension CTModel {
  static let screenDimensions: SIMD3<Float> = [1.6, 0.9, 0]
  static let frameDimensions: SIMD3<Float> = [1.6 + 0.03, 0.9 + 0.03, 0.05]
  static let screenPosition: SIMD3<Float> = [0, 0, CTModel.frameDimensions.z / 2.0 + 0.001]
  
  static let brandPosition: SIMD3<Float> = [
    -CTModel.screenDimensions.x / 2,
     CTModel.screenDimensions.y / 2 + 0.001,
     CTModel.frameDimensions.z / 2.0 + 0.001
  ]
  
  static let ledPosition: SIMD3<Float> = [
    0,
    -CTModel.frameDimensions.y / 2.0 + 0.0075,
    CTModel.frameDimensions.z / 2.0
  ]
  
  static let progressBarPosition: SIMD3<Float> = [0, -CTModel.frameDimensions.y / 2.0 - 0.02, 0]
  
  
  static let yaoHuaPlate = CTModel(
    name: "YaoHuaPlate"
  )

  static let chunXiPlate = CTModel(
    name: "ChunXiPlate"
  )
  
  static let yaoHuaIntro = CTModel(name: "YaoHuaIntroSD", scale: 1.0, category: .video)
  
  static let chunXiIntro = CTModel(name: "ChunXiIntroSD", scale: 1.0, category: .video)
  
  static let siGuaSi = CTModel(name: "SiGuaSi", scale: 0.02)
}
