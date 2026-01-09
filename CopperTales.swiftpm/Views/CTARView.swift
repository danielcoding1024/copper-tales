//
//  CTARView.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/27.
//

import ARKit
import RealityKit

class CTARView: ARView {
  var focusEntity: FocusEntity?
  
  required convenience init(frame frameRect: CGRect) {
    self.init(frame: frameRect, planeDetection: [.horizontal, .vertical])
  }
  
  init(frame frameRect: CGRect, planeDetection: ARWorldTrackingConfiguration.PlaneDetection) {
    super.init(frame: frameRect)
    
    focusEntity = FocusEntity(on: self, focus: .classic)
    configure(planeDetection: planeDetection)
  }
  
  @MainActor @preconcurrency required dynamic init?(coder decoder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  func configure(planeDetection: ARWorldTrackingConfiguration.PlaneDetection) {
    let config = ARWorldTrackingConfiguration()
    config.planeDetection = planeDetection
    
    session.run(config, options: [.resetTracking])
  }
}
