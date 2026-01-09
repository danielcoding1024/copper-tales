//
//  CTARViewContainer.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/27.
//

import SwiftUI
import Combine
import RealityKit
import AVFoundation
import ARKit

fileprivate var player: AVPlayer?


class HeadTextAnchor: Entity, HasAnchoring {
  required init() {
    super.init()
    
    // Create text entities for both sides
    let leftText = createTextEntity("Left Text", position: SIMD3(-0.01, 0.05, 0))
    let rightText = createTextEntity("Right Text", position: SIMD3(0.01, 0.05, 0))
    
    // Add the text entities to the anchor
    self.addChild(leftText)
    self.addChild(rightText)
    
    // Set the anchoring to face
    self.anchoring = AnchoringComponent(.face)
  }
    
  func createTextEntity(_ text: String, position: SIMD3<Float>) -> Entity {
    let mesh = MeshResource.generateText(text, extrusionDepth: 0.01, font: .systemFont(ofSize: 0.1), alignment: .center)
    let material = SimpleMaterial(color: .white, isMetallic: false)
    let model = ModelEntity(mesh: mesh, materials: [material])
    model.position = position
    return model
  }
}


struct CTARViewContainer: UIViewRepresentable {
  @Binding var currentTrackingMode: ARMode
  @Binding var currentJourney: Journey
  @Environment(CTPlacementSettings.self) var placementSettings
  
  func makeUIView(context: Context) -> CTARView {
    let arView =  placementSettings.setupARView(for: currentTrackingMode)
    arView.scene.subscribe(to: SceneEvents.Update.self) { event in
      updateScene(for: arView)
    }
    .store(in: &context.coordinator.subscriptions)
    
    return arView
  }
  
  func updateUIView(_ uiView: CTARView, context: Context) {
//    placementSettings.switchTrackingMode(to: currentTrackingMode)
  }
  
  func makeCoordinator() -> Coordinator {
    let coord = Coordinator()
    
    return coord
  }
  
  func updateScene(for arView: CTARView) {
    switch currentTrackingMode {
      case .world:
        updatePlaneMode(for: arView)
      default:
        break
    }
  }
  
  func updatePlaneMode(for arView: CTARView) {
    if let fe = arView.focusEntity {
      placementSettings.isOnPlane = fe.onPlane
      placementSettings.currentPlane = fe.currentAlignment
    }
    
    arView.focusEntity?.isEnabled = (placementSettings.selectedModel != nil)
    
    if let selectedModel = placementSettings.confirmedModel {
      place(selectedModel, in: arView)
      placementSettings.confirmedModel = nil
      
      if selectedModel.category == .video, selectedModel.player != nil {
        selectedModel.playVideo()
        addPlayerEndObserver(player: selectedModel.player!)
      }
      
      Logger.log("Place Model \(selectedModel.name) in ARView.")
    }
  }
  
  func place(_ model: CTModel, in arView: CTARView) {
    if let modelEntity = model.modelEntity,
       let focusPos = arView.focusEntity?.position,
      let cameraTransform = arView.session.currentFrame?.camera.transform {
      let cloned = modelEntity.clone(recursive: true)

      // Calculate the vector from the model to the camera on the XZ plane
      let cameraPos = cameraTransform.columns.3
      let faceToCamera = SIMD3<Float>(cameraPos.x - focusPos.x, 0, cameraPos.z - focusPos.z)
      let nor = normalize(faceToCamera)
      let angle = atan2(nor.x, nor.z)
      
      cloned.transform.rotation = simd_quatf(angle: angle, axis: [0, 1, 0])
      cloned.generateCollisionShapes(recursive: true)
      
      let anchorEntity = AnchorEntity(world: focusPos)
      
      if model.category == .video {
        arView.installGestures([.translation], for: cloned)
        
        placementSettings.player = model.player
        
        // The LED indicator of TV
        let led = ledLight()
        led.setPosition(CTModel.ledPosition, relativeTo: model.modelEntity)
        addBreathingAnimation(led)
        cloned.addChild(led)
        
        // Position the cylinder beneath the cloned model
        let bar = progressBar(model.player!)
        bar.setPosition(CTModel.progressBarPosition, relativeTo: model.modelEntity)
        cloned.addChild(bar)
      }
      else {
        arView.installGestures([.translation, .rotation], for: cloned)
      }
      
      anchorEntity.addChild(cloned)
      arView.scene.addAnchor(anchorEntity)
    }
  }
  
  private func updateModelScale(arView: ARView, model: ModelEntity) {
    guard let cameraTransform = arView.session.currentFrame?.camera.transform else { return }
    
    let cameraPosition = simd_make_float3(cameraTransform.columns.3) // Extract camera position
    let modelPosition = model.transform.translation // Model's position
    
    let distance = simd_distance(cameraPosition, modelPosition)
    
    // Adjust the scale based on distance
    let scale = max(0.1, 0.5 / distance) // Example scaling factor (adjust as needed)
    model.scale = SIMD3<Float>(repeating: scale)
  }
}

// Video related helper methods
extension CTARViewContainer {
  // Helper methods for the TV model
  func progressBar(_ player: AVPlayer) -> ModelEntity {
    let cylinderInner = ModelEntity(mesh: .generateCylinder(height: 0, radius: 0.008))
    cylinderInner.model?.materials = [SimpleMaterial(color: .blue, isMetallic: false)]
    
    let cylinderOuter = ModelEntity(mesh: .generateCylinder(height: CTModel.frameDimensions.x, radius: 0.01))
    let transparentMaterial = SimpleMaterial(
        color: UIColor.gray.withAlphaComponent(0.5), // 50% transparent gray
        isMetallic: false
    )
    
    cylinderOuter.model?.materials = [transparentMaterial]
    
    cylinderOuter.addChild(cylinderInner)
    cylinderOuter.transform.rotation = simd_quatf(angle: -1 * .pi / 2, axis: [0, 0, 1])
    
    let heightOuter = CTModel.frameDimensions.x
    let heightInner = heightOuter / 2.0
    cylinderInner.setPosition([0, -(heightOuter - heightInner) / 2.0, 0], relativeTo: cylinderOuter)
    
    monitorVideoProgress(player: player, progressBar: cylinderInner, relativeTo: cylinderOuter)
    
    return cylinderOuter
  }
  
  func monitorVideoProgress(
    player: AVPlayer, progressBar: ModelEntity, relativeTo cylinderOuter: ModelEntity) {
    guard let totalDuration = player.currentItem?.duration.seconds else { return }
    var cancellable: AnyCancellable?
    
    cancellable = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect().sink { _ in
      let progress = player.currentTime().seconds / totalDuration
        
      // Update progress bar scale
      let height = Float(progress) * CTModel.frameDimensions.x
      
      let newMesh = MeshResource.generateCylinder(height: height, radius: 0.008)
      progressBar.model?.mesh = newMesh
      
      let heightOuter = CTModel.frameDimensions.x
      let heightInner = height
      
      progressBar.setPosition([0, -(heightOuter - heightInner) / 2.0, 0], relativeTo: cylinderOuter)
      
      if progress >= 1.0 {
          cancellable?.cancel()
      }
    }
  }
  
  func addPlayerEndObserver(player: AVPlayer) {
    NotificationCenter.default.addObserver(
      forName: AVPlayerItem.didPlayToEndTimeNotification,
      object: player.currentItem,
      queue: .main) { _ in
        Logger.log("The intro clip was finished playing.")
        AppModel.shared.clipFinished = true
        
        if currentJourney == .yaohuaClipPlaying {
          currentJourney = .yaohuaGamePrep
        }
        else if currentJourney == .chunxiClipPlaying {
          currentJourney = .chunxiGamePrep
        }
      }
  }
  
  func ledLight() -> ModelEntity {
    // Create a sphere to represent the LED light
    let sphere = MeshResource.generateSphere(radius: 0.0075) // 2 cm sphere
    
    // Create a material with emissive properties
    let material = SimpleMaterial(color: .red, isMetallic: false)
    
    // Create an entity with the sphere and material
    let ledEntity = ModelEntity(mesh: sphere, materials: [material])
    ledEntity.name = "LED"
    
    return ledEntity
  }
  
  func addBreathingAnimation(_ ledEntity: ModelEntity) {
    // Timer to animate the color
    Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
      // Compute the oscillating color factor
      let time = Date().timeIntervalSince1970
      let factor = abs(sin(time)) // Oscillates between 0 and 1
      
      // Generate the new color
      let color = UIColor(red: CGFloat(factor), green: 0, blue: 0, alpha: 1)
      
      // Create a new material
      let newMaterial = SimpleMaterial(color: color, isMetallic: false)
      
      // Update the ball's material
      ledEntity.model?.materials = [newMaterial]
    }
  }
}

extension CTARViewContainer  {
  class Coordinator: NSObject {
    weak var arView: CTARView? = nil
    var subscriptions = Set<AnyCancellable>()
  }
}
