//
//  FocusEntity.swift
//  PumpItUp
//
//  Created by bx11 on 2024/8/15.
//
#if canImport(ARKit)
import ARKit
#endif

import Combine
import RealityKit
import Foundation

protocol HasFocusEntity: Entity {
  
}

extension HasFocusEntity {
  var focus: FocusEntityComponent {
    get {
      self.components[FocusEntityComponent.self] ?? FocusEntityComponent.classic
    }
    set {
      self.components[FocusEntityComponent.self] = newValue
    }
  }
  
  var segments: [FocusEntity.Segment] {
    get { self.focus.segments }
    set { self.focus.segments = newValue }
  }
  
  var isOpen: Bool {
    get { focus.isOpen }
    set { focus.isOpen = newValue }
  }
  
  #if canImport(ARKit)
  var allowedRaycasts: [ARRaycastQuery.Target] {
    get { focus.allowedRaycasts }
    set { focus.allowedRaycasts = newValue }
  }
  #endif
}

class FocusEntity: Entity, HasAnchoring, HasFocusEntity {
  weak var arView: ARView?
  
  let positionEntity = Entity()
  var cameraAnchor: AnchorEntity!
  
  /// Whether FocusEntity is on a plane or not
  var onPlane: Bool = false
  /// Whether the focus square is being animated
  var isAnimating: Bool = false
  var isChangingAlignment: Bool = false
  
  var updateCancellable: Cancellable? = nil
  var isAutoUpdating: Bool = false
  
  var state: State = .initializing {
    didSet {
      guard state != oldValue else { return }
      
      switch state {
        case .initializing:
          if oldValue != .initializing {
            displayAsBillboard()
            // TODO: - Notify delegate method
          }
        #if canImport(ARKit)
        case let .tracking(raycastResult, _):
          let stateChanged = oldValue == .initializing
          
//          if stateChanged && self.anchor != nil {
//            self.anchoring = AnchoringComponent(.world(transform: Transform.identity.matrix))
//          }
          
          let planeAnchor = raycastResult.anchor as? ARPlaneAnchor
          
          if let planeAnchor = planeAnchor {
            entityOnPlane(raycastResult: raycastResult, planeAnchor: planeAnchor)
          }
          else {
            entityOffPlane(raycastResult: raycastResult)
          }
          
          if scaleEntityBasedOnDistance,
             let cameraTransform = arView?.cameraTransform {
            self.scale = .one * scaleBasedOnDistance(cameraTransform: cameraTransform)
          }
          
          if stateChanged {
            // TODO: Notify delegate
          }
          
          currentPlaneAnchor = planeAnchor
        #endif
      }
    }
  }
  
  // MARK: - Recent FocusEntity data
  var recentAlignments: [ARPlaneAnchor.Alignment] = []
  var recentPositions: [SIMD3<Float>] = []
  
  var anchorsOfVisitedPlanes: Set<ARAnchor> = []
  
  
  #if canImport(ARKit)
  /// The focus squre's current alignment
  var currentAlignment: ARPlaneAnchor.Alignment?
  var currentPlaneAnchor: ARPlaneAnchor? {
    didSet {
      if (oldValue == nil && currentPlaneAnchor == nil) || (currentPlaneAnchor == oldValue) {
        return
      }
      
      // TODO: Notify delegate
    }
  }
  #endif
  
  var scaleEntityBasedOnDistance = true
  
  // MARK: - Initializers
  required init(on arView: ARView, focus: FocusEntityComponent) {
    self.arView = arView
    
    super.init()
    
    self.focus = focus
    self.name = "FocusEntity"
    self.orientation = simd_quatf(angle: Float.pi / 2, axis: [1, 0, 0])
    
    self.addChild(positionEntity)
    
    cameraAnchor = AnchorEntity(.camera)
    arView.scene.addAnchor(cameraAnchor)
    
    displayAsBillboard()
    arView.scene.addAnchor(self)
    
    setAutoUpdate(to: true)
    
    switch focus.style {
      case .colored(_, _, _, _):
        break
      case .classic:
        guard let classicStyle = focus.classicStyle else { return }
        setupClassic(classicStyle)
    }
  }
  
  convenience init(on arView: ARView, style: FocusEntityComponent.Style) {
    self.init(on: arView, focus: FocusEntityComponent(style: style))
  }
  
  required public init() {
    fatalError("init() has not been implemented")
  }
}

// MARK: - Types
extension FocusEntity {
  enum State: Equatable {
    case initializing
    #if canImport(ARKit)
    case tracking(raycastResult: ARRaycastResult, camera: ARCamera)
    #endif
  }
}

// MARK: - Helper methods
/// Methods for internal use of `FocusEntity`.
extension FocusEntity {
  /// Display the focus square parallel to the camera plane.
  func displayAsBillboard() {
    onPlane = false
    
    #if canImport(ARKit)
    currentAlignment = nil
    #endif
    
    focusEntityStateChanged()
  }
  
  /// Place the focus square in front of the camera instead
  /// of on a plane.
  func putInFrontOfCamera() {
    let newPosition = cameraAnchor.convert(position: [0, 0, -1], to: nil)
    recentPositions.append(newPosition)
    self.position = newPosition
    updatePosition()
    
    var newRotation = arView?.cameraTransform.rotation ?? simd_quatf()
    newRotation *= simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
    performAlignmentAnimation(to: newRotation)
  }
  
  func focusEntityStateChanged() {
    guard !isAnimating else { return }
    
    switch self.focus.style {
      case .classic:
        if onPlane {
          onPlaneAnimation()
        }
        else {
          offPlaneAnimation()
        }
      case .colored:
        // TODO: - Handle colored style later
        return
    }
  }
  
  func setAutoUpdate(to autoUpdate: Bool) {
    guard autoUpdate != self.isAutoUpdating,
      !(autoUpdate && arView == nil) else {
      return
    }
    
    updateCancellable?.cancel()
    
    if autoUpdate {
      #if canImport(ARKit)
      updateCancellable = arView?.scene.subscribe(
        to: SceneEvents.Update.self, self.updateFocusEntity)
      #endif
    }
  }
  
  func scaleBasedOnDistance(cameraTransform: Transform) -> Float {
    let distanceFromCamera = simd_length(self.position(relativeTo: nil) - cameraTransform.translation)

    if distanceFromCamera < 0.7 {
      //print("< 0.7, scale to \(distanceFromCamera / 0.7)")
      return distanceFromCamera / 0.7
    }
    else {
      //print(">= 0.7, scale to \(0.25 * distanceFromCamera + 0.825)")
      return 0.25 * distanceFromCamera + 0.825
    }
  }
  
  #if canImport(ARKit)
  func updateFocusEntity(event: SceneEvents.Update? = nil) {
    guard let camera = arView?.session.currentFrame?.camera,
          case .normal = camera.trackingState,
          let result = smartRaycast() else {
      putInFrontOfCamera()
      state = .initializing
      return
    }
    
    state = .tracking(raycastResult: result, camera: camera)
  }
  
  private func entityOffPlane(raycastResult: ARRaycastResult) {
    onPlane = false
    
    focusEntityStateChanged()
    
    let position = raycastResult.worldTransform.translation
    
    if currentAlignment != .none {
      // It's ready to move to a new surface
      recentPositions.append(position)
      performAlignmentAnimation(to: raycastResult.worldTransform.orientation)
    }
    else {
      putInFrontOfCamera()
    }
    
    updateTransform(raycastResult: raycastResult)
  }
  
  func entityOnPlane(raycastResult: ARRaycastResult, planeAnchor: ARPlaneAnchor) {
    onPlane = true
    
    focusEntityStateChanged()
    
    anchorsOfVisitedPlanes.insert(planeAnchor)
    let position = raycastResult.worldTransform.translation
    
    if currentAlignment != .none {
      recentPositions.append(position)
    }
    else {
      putInFrontOfCamera()
    }
    
    updateTransform(raycastResult: raycastResult)
  }
  
  #endif
}
