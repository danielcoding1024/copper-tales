//
//  USDZModelView.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/7.
//
import SwiftUI
import RealityKit

struct USDZ3DView: UIViewRepresentable {
  let modelName: String
  let size: CGSize
  
  func makeUIView(context: Context) -> ARView {
    let arView = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: true)
    arView.environment.background = .color(.clear)
    
    // Load the USDZ model
    do {
      let modelEntity = try Entity.loadModel(named: modelName)
//      let rotationAngle = Float(5 * Double.pi / 180)
//      modelEntity.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
      modelEntity.transform.rotation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
      
      let bounds = modelEntity.visualBounds(relativeTo: nil)
      
      // Attach the model to an anchor
      let anchor = AnchorEntity(world: [0, -bounds.max.y / 2, -5.2]) // Adjust position if needed
      anchor.addChild(modelEntity)
      arView.scene.anchors.append(anchor)

      // Add a custom pan gesture recognizer for rotation
      let panGesture = UIPanGestureRecognizer(target: context.coordinator, action: #selector(context.coordinator.handlePanGesture(_:)))
      arView.addGestureRecognizer(panGesture)

      // Store the model entity in the coordinator for manipulation
      context.coordinator.modelEntity = modelEntity
    } catch {
      print("Error loading model: \(error.localizedDescription)")
    }

    return arView
  }

  func updateUIView(_ uiView: ARView, context: Context) {
    // Updates if needed
  }

  func makeCoordinator() -> Coordinator {
    Coordinator()
  }

  class Coordinator: NSObject {
    var modelEntity: Entity?
    private var lastRotation: Float = 0.0 // Track the last rotation value

    @objc func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
      guard let modelEntity = modelEntity else { return }

      let translation = gesture.translation(in: gesture.view)
      let rotationAmount = Float(translation.x) * 0.005 // Adjust sensitivity
      let newRotation = lastRotation + rotationAmount

      // Apply rotation around the Y-axis
      modelEntity.transform.rotation =  simd_quatf(angle: newRotation, axis: [0, 1, 0]) *  simd_quatf(angle: .pi / 2, axis: [1, 0, 0])

      if gesture.state == .ended {
        lastRotation = newRotation // Save the last rotation when the gesture ends
      }
    }
  }
}

extension USDZ3DView {
  
  func scaleModelToFitContainer(modelEntity: ModelEntity, containerSize: CGSize) {
    // Get the bounding box of the model
    let bounds = modelEntity.visualBounds(relativeTo: nil)
    
    // Compute the scale factor
    let modelSize = bounds.extents
    let maxDimension = max(modelSize.x, modelSize.y, modelSize.z)
    let containerMaxDimension = min(containerSize.width, containerSize.height)
    
    // Scale the model proportionally
    let scaleFactor = Float(containerMaxDimension) / maxDimension
    modelEntity.scale = SIMD3<Float>(repeating: scaleFactor)
  }
}
