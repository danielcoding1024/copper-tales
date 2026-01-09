//
//  CTPlacementSettings.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/27.
//
import ARKit
import Combine
import RealityKit
import Observation
import AVFoundation

enum ARMode: String {
  case world
  case face
}

enum Hero: String, CaseIterable {
  case baoZheng = "Bao Zheng"
  case caocao = "Cao Cao"
  case guanYu = "Guan Yu"
  
  var eyeLPos:  SIMD3<Float> {
    switch self {
      case .baoZheng:
        return [-0.03, 0.029, 0.038]
      case .caocao:
        return [-0.03, 0.03, 0.035]
      case .guanYu:
        return [-0.035, 0.031, 0.035]
    }
  }
  
  var eyeRPos:  SIMD3<Float> {
    switch self {
      case .baoZheng:
        return [0.03, 0.029, 0.038]
      case .caocao:
        return [0.03, 0.03, 0.035]
      case .guanYu:
        return [0.035, 0.031, 0.035]
    }
  }
  
  var eyeScale: Float {
    switch self {
      case .baoZheng:
        return 0.016
      case .caocao:
        return 0.016
      case .guanYu:
        return 0.018
    }
  }
  
  var facePos:  SIMD3<Float> {
    switch self {
      case .baoZheng:
        return [0, -0.1, 0.04]
      case .caocao:
        return [0, -0.1, 0.044]
      case .guanYu:
        return [0, -0.1, 0.05]
    }
  }
  
  var faceScale: Float {
    switch self {
      case .baoZheng:
        return 0.022
      case .caocao:
        return 0.023
      case .guanYu:
        return 0.023
    }
  }
  
  var mousePos:  SIMD3<Float> {
    switch self {
      case .baoZheng:
        return [0, -0.1, 0.04]
      case .caocao:
        return [0, -0.1, 0.044]
      case .guanYu:
        return [0, -0.1, 0.05]
    }
  }
  
  var mouseScale: Float {
    switch self {
      case .baoZheng:
        return 0.022
      case .caocao:
        return 0.023
      case .guanYu:
        return 0.023
    }
  }
}

fileprivate var player: AVPlayer?

@Observable class CTPlacementSettings: NSObject {
  var arView: ARView?
  var subscriptions = Set<AnyCancellable>()
  
  var player: AVPlayer?
  
  var selectedModel: CTModel? = nil {
    willSet {
      let name = selectedModel?.name ?? "nil"
      Logger.log("Setting selected model to: \(name).")
    }
  }
  
  var confirmedModel: CTModel? = nil {
    willSet {
      let name = selectedModel?.name ?? "nil"
      Logger.log("Setting confirmed model to: \(name).")
    }
  }
  
  var isOnPlane: Bool = false
  
  var currentPlane: ARPlaneAnchor.Alignment? = .horizontal
  
  var currentChunXiGameStep = 1
  
  /**
   * For face tracking only.
   */
  var currentHero: Hero = .baoZheng
  
  var heroChangedFromL = false
  var heroChangedFromR = false
  
  var heroName: ModelEntity?
}

extension CTPlacementSettings {
  func setupARView(for mode: ARMode) -> CTARView {
    let arView = CTARView(frame: .zero)
    self.arView = arView
    arView.session.delegate = self // Set the ARSession delegate
    switchTrackingMode(to: mode)
    
    heroName = createTextEntity(currentHero.rawValue)
    
    return arView
  }

  func switchTrackingMode(to mode: ARMode) {
    guard let arView = arView else { return }

    let configuration: ARConfiguration
    switch mode {
    case .world:
        let worldConfig = ARWorldTrackingConfiguration()
        worldConfig.planeDetection = [.horizontal, .vertical]
        configuration = worldConfig
    case .face:
        let faceConfig = ARFaceTrackingConfiguration()
        configuration = faceConfig
    }
    
    arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
  }
}

extension CTPlacementSettings : ARSessionDelegate {
  
  func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
    for anchor in anchors {
      if let faceAnchor = anchor as? ARFaceAnchor {
        Task {
          await addModelsToFace(faceAnchor: faceAnchor)
        }
      }
    }
  }
  
  func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
    for anchor in anchors {
      if let faceAnchor = anchor as? ARFaceAnchor {
        updateModelsOnFace(faceAnchor: faceAnchor)
      }
    }
  }
  
}

// Helper methods for face changing.
extension CTPlacementSettings {
  private func addModelsToFace(faceAnchor: ARFaceAnchor) async {
    guard let arView = arView else { return }
    
    await arView.scene.anchors.removeAll()
    
    let hero: CTFaceModel
    switch currentHero {
      case .baoZheng:
        hero = CTFaceModel.baozheng
      case .caocao:
        hero = CTFaceModel.caocao
      case .guanYu:
        hero = CTFaceModel.guanyu
    }
    
    if let leftEye = try? await ModelEntity(named: hero.leftEye),
      let rightEye = try? await ModelEntity(named: hero.rightEye),
      let face = try? await ModelEntity(named: hero.face),
      let mouth = try? await ModelEntity(named: hero.mouth),
      let heroName = heroName {
        let faceEntity = await AnchorEntity(anchor: faceAnchor)
      
        await leftEye.setName("LeftEye")
        await leftEye.setScale(currentHero.eyeScale)
        await leftEye.setPosition(currentHero.eyeLPos, relativeTo: nil)
        await faceEntity.addChild(leftEye)
        
        await rightEye.setName("RightEye")
        await rightEye.setScale(currentHero.eyeScale)
        await rightEye.setPosition(currentHero.eyeRPos, relativeTo: nil)
        await faceEntity.addChild(rightEye)

        await mouth.setName("Mouth")
        await mouth.setScale(currentHero.mouseScale)
        await mouth.setPosition(currentHero.mousePos, relativeTo: nil)
        await faceEntity.addChild(mouth)

        await face.setScale(currentHero.faceScale) // 0.058
        await face.setPosition(currentHero.facePos, relativeTo: nil)
        await faceEntity.addChild(face)
     
        let bounds = await heroName.visualBounds(relativeTo: nil)
        await heroName.setPosition([-bounds.extents.x / 2.0, 0.17, 0], relativeTo: nil)
        await faceEntity.addChild(heroName)

        await arView.scene.addAnchor(faceEntity)
      }
    // End of Task
  }
  
  // Helper method to create a text entity
  private func createTextEntity(_ text: String) -> ModelEntity {
    let textMesh = MeshResource.generateText(
        text,
        extrusionDepth: 0.002,
        font: .systemFont(ofSize: 0.05, weight: .bold),
        containerFrame: .zero,
        alignment: .center,
        lineBreakMode: .byWordWrapping
    )
    let material = SimpleMaterial(color: .white, isMetallic: false)
    let textEntity = ModelEntity(mesh: textMesh, materials: [material])

    return textEntity
  }
  
  func updateCurrentHero(_ newHero: Hero) {
    currentHero = newHero
    heroName = createTextEntity(currentHero.rawValue)
    guard let arView = arView else { return }
    
    arView.scene.anchors.removeAll() // Clear existing anchors
    let config = ARFaceTrackingConfiguration()
    arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
  }
  
  func updateModelsOnFace(faceAnchor: ARFaceAnchor) {
    guard let arView = arView else { return }

    // Iterate over all anchors in the scene
    for anchor in arView.scene.anchors {
      if let faceEntity = anchor as? AnchorEntity {
        for child in faceEntity.children {
          if let model = child as? ModelEntity {
            switch model.name {
              case "LeftEye":
                let leftEyeTransform = faceAnchor.leftEyeTransform
                
                let forwardVector = normalize(SIMD3<Float>(leftEyeTransform.columns.2.x, 0, leftEyeTransform.columns.2.z))
                let horizontalAngle = atan2(forwardVector.x, forwardVector.z)
                let yAxisRotation = simd_quatf(angle: horizontalAngle, axis: [0, 1, 0])
                
                let upVector = normalize(SIMD3<Float>(0, leftEyeTransform.columns.1.y, leftEyeTransform.columns.1.z))
                let verticalAngle = atan2(upVector.y, upVector.z)
                let xAxisRotation = simd_quatf(angle: -verticalAngle + .pi / 2, axis: [1, 0, 0])

                let combinedRotation = xAxisRotation * yAxisRotation
                model.orientation = combinedRotation
              case "RightEye":
                let rightEyeTransform = faceAnchor.rightEyeTransform

                let forwardVector = normalize(SIMD3<Float>(rightEyeTransform.columns.2.x, 0, rightEyeTransform.columns.2.z))
                let horizontalAngle = atan2(forwardVector.x, forwardVector.z)
                let yAxisRotation = simd_quatf(angle: horizontalAngle, axis: [0, 1, 0])
                
                let upVector = normalize(SIMD3<Float>(0, rightEyeTransform.columns.1.y, rightEyeTransform.columns.1.z))
                let verticalAngle = atan2(upVector.y, upVector.z)
                let xAxisRotation = simd_quatf(angle: -verticalAngle + .pi / 2, axis: [1, 0, 0])

                let combinedRotation = xAxisRotation * yAxisRotation
                model.orientation = combinedRotation
              case "Mouth":
                let valueL = faceAnchor.blendShapes[.mouthLeft]?.floatValue ?? -1
                let valueR = faceAnchor.blendShapes[.mouthRight]?.floatValue ?? -1
                
                if currentChunXiGameStep == 1 {
                  lookLeft(valueL: valueL, valueR: valueR)
                }
                else if currentChunXiGameStep == 2 {
                  lookRight(valueL: valueL, valueR: valueR)
                }
                else {
                  
                  lookBoth(valueL: valueL, valueR: valueR)
                }
            
                // Adjust mouth position or scale based on `.jawOpen`
                let jawOpenAmount = faceAnchor.blendShapes[.jawOpen]?.floatValue ?? 0.0
                model.orientation = simd_quatf(angle: deg2Rad((70 * jawOpenAmount)), axis: [1, 0, 0])
              default:
                break
            }
          }
        } // End for child in faceEntity.children
      }
    } // End for anchor in arView.scene.anchors
  }
  
  func deg2Rad(_ value: Float) -> Float {
    return value * .pi / 180.0
  }
  
  func isLookingAside(_ value: Float) -> Bool {
    return value > 0.06
  }
  
  func isLookingCenter(_ value: Float) -> Bool {
    return value >= 0 && value <= 0.002
  }
  
  func switchHero() {
    print("Looking aside")
    
    Task { play() }
    
    var tmp = Hero.allCases.randomElement() ?? .baoZheng
    
    while tmp == currentHero {
      tmp = Hero.allCases.randomElement() ?? .baoZheng
    }
    
    print("Set new hero to \(currentHero.rawValue)")
    updateCurrentHero(tmp)
  }
  
  func lookLeft(valueL: Float, valueR: Float) {
    if valueL != 0 && valueR == 0 {
      if isLookingAside(valueL) && heroChangedFromL == false {
        switchHero()
        heroChangedFromL = true
        
        if currentChunXiGameStep <= 3 {
          currentChunXiGameStep += 1
        }
        
      }
      else if isLookingCenter(valueL) && heroChangedFromL {
        heroChangedFromL = false
      }
    }
  }
  
  func lookRight(valueL: Float, valueR: Float) {
    if valueL == 0 && valueR != 0 {
      if isLookingAside(valueR) && heroChangedFromR == false {
        switchHero()
        heroChangedFromR = true
        
        if currentChunXiGameStep <= 3 {
          currentChunXiGameStep += 1
        }
      }
      else if isLookingCenter(valueR) && heroChangedFromR {
        heroChangedFromR = false
      }
    }
  }
  
  func lookBoth(valueL: Float, valueR: Float) {
    if valueL != 0 && valueR == 0 {
      if isLookingAside(valueL) && heroChangedFromL == false {
          switchHero()
          heroChangedFromL = true
      }
      else if isLookingCenter(valueL) && heroChangedFromL {
        heroChangedFromL = false
      }
    }
    else if valueL == 0 && valueR != 0 {
      if isLookingAside(valueR) && heroChangedFromR == false {
          switchHero()
        heroChangedFromR = true
      }
      else if isLookingCenter(valueR) && heroChangedFromR {
        heroChangedFromR = false
      }
    }
  }
  
  func play() {
    guard let url = Bundle.main.url(
      forResource: "FaceChangingNotification", withExtension: "m4a") else {
      print("Audio file not found")
      return
    }
    
    let playerItem = AVPlayerItem(url: url)
    player = AVPlayer(playerItem: playerItem)
    player?.play()
  }
}

