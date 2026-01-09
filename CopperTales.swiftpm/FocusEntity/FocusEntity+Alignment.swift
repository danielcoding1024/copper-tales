//
//  FocusEntity+Alignment.swift
//  PumpItUp
//
//  Created by bx11 on 2024/8/18.
//

import ARKit

extension FocusEntity {
  
  func getCamVector() -> (position: SIMD3<Float>, direction: SIMD3<Float>)? {
    guard let camTransform = arView?.cameraTransform else {
      return nil
    }
    
    let camDirection = camTransform.matrix.columns.2
    
    return (camTransform.translation, -[camDirection.x, camDirection.y, camDirection.z])
  }
  
  #if canImport(ARKit)
  /// `ARRaycastResult` if an existing plane geometry or an estimated plane are found
  /// `nil` Otherwise
  func smartRaycast() -> ARRaycastResult? {
    guard let (pos, dir) = getCamVector() else {
      return nil
    }
    
    for target in allowedRaycasts {
      let query = ARRaycastQuery(origin: pos, direction: dir, allowing: target, alignment: .any)
      let results = arView?.session.raycast(query) ?? []
      
      if let result = results.first(where: { $0.target == target }) {
        return result
      }
    }
    
    return nil
  }
  #endif
  
  func performAlignmentAnimation(to newOrientation: simd_quatf) {
    orientation = simd_slerp(orientation, newOrientation, 0.15)
    isChangingAlignment = shouldContinueAlignmentAnimation(to: newOrientation)
  }
  
  func shouldContinueAlignmentAnimation(to newOrientation: simd_quatf) -> Bool {
    let testVector = simd_float3(repeating: 1 / sqrtf(3))
    let p1 = orientation.act(testVector)
    let p2 = newOrientation.act(testVector)
    let dot = simd_dot(p1, p2)
    
    return dot < 0.999
  }
}

extension FocusEntity {
  /// Update the position of the focus square.
  func updatePosition() {
    /// Using the most recent 10 positions to calculate an average.
    recentPositions = Array(recentPositions.suffix(10))
    
    let average = recentPositions.reduce(SIMD3<Float>.zero, { $0 + $1 }) / Float(recentPositions.count)
    
    /// Move to the average position to avoid jitter.
//    self.position = average
    self.position = recentPositions.last ?? average
  }
  
  #if canImport(ARKit)
  /// Update the transform of the focus square to be aligned with the camera
  func updateTransform(raycastResult: ARRaycastResult) {
    updatePosition()
    
    if state != .initializing {
      updateAlignment(raycastResult: raycastResult)
    }
  }
  
  func updateAlignment(raycastResult: ARRaycastResult) {
    
    var targetAlignment = raycastResult.worldTransform.orientation
    
    var alignment: ARPlaneAnchor.Alignment?
    
    if let planeAnchor = raycastResult.anchor as? ARPlaneAnchor {
      alignment = planeAnchor.alignment
      
      if targetAlignment.act([0, 1, 0]).y < -0.9 {
        targetAlignment *= simd_quatf(angle: .pi, axis: [0, 1, 0])
      }
    }
    else if raycastResult.targetAlignment == .horizontal {
      alignment = .horizontal
    }
    else if raycastResult.targetAlignment == .vertical {
      alignment = .vertical
    }
    
    if alignment != nil {
      recentAlignments.append(alignment!)
    }
    
    recentAlignments = Array(recentAlignments.suffix(20))
    
    let total = recentAlignments.count
    let horizontalHistories = recentAlignments.filter { $0 == .horizontal }.count
    let verticalHistories = recentAlignments.filter { $0 == .vertical }.count
    
    if alignment == .horizontal && horizontalHistories > total * 3 / 4 ||
        alignment == .vertical && verticalHistories > total / 2 ||
        raycastResult.anchor is ARPlaneAnchor {
      if alignment != currentAlignment || 
        (alignment == .vertical && shouldContinueAlignmentAnimation(to: targetAlignment)) ||
        (alignment == .horizontal && shouldContinueAlignmentAnimation(to: targetAlignment)) {
        isChangingAlignment = true
        currentAlignment = alignment
      }
    }
    else {
      return
    }
    
    if isChangingAlignment {
      performAlignmentAnimation(to: targetAlignment)
    }
    else {
      orientation = targetAlignment
    }
    
//    if raycastResult.targetAlignment == .horizontal {
//      currentAlignment = .horizontal
//    } else if raycastResult.targetAlignment == .vertical {
//      currentAlignment = .vertical
//    }
  }
  #endif
}
