//
//  Segment.swift
//  PumpItUp
//
//  Created by bx11 on 2024/8/15.
//

import RealityKit

extension FocusEntity {
  ///
  /// A short line segment of the open and close square.
  ///
  /// `Entity`: An element of a RealityKit scene to which you **attach
  /// components** that provide **appearance and behavior**
  /// characteristics for the entity.
  ///
  /// `HasModel`: An interface that provides **meshes and materials**
  /// to define the **visual appearance of an entity**. It defines
  /// an attribute `model` of type `ModelComponent`.
  class Segment: Entity, HasModel {
    // MARK: - Configuration
    /// We can think of a segment as a rectangle. `thickness` defines
    /// the length of the shorter side and `length` defines the longer
    /// side.
    ///
    /// When RealityKit find a plane, it will display a closed square
    /// to help people place the model. This closed square is formed by
    /// 8 `Segment` objects (A 1x1 square), each with a lengh of `length`.
    ///
    static let thickness: Float = 0.02
    static let length: Float = 0.5
    
    /// While RealityKit is detecting a surface, it will display an open
    /// square to indicate people. This open square is also formed by
    /// 8 `Segment` object, each with a length of `openLength`.
    static let openLength: Float = 0.2
    
    // MARK: - Attributes
    let corner: Corner
    let alignment: Alignment
    
    // MARK: - Initializers
    init(name: String, corner: Corner, alignment: Alignment, color: Material.Color) {
      self.corner = corner
      self.alignment = alignment
      
      let mat: Material
      
      if #available(iOS 15.0, *) {
        var pbrMat = PhysicallyBasedMaterial()
        pbrMat.baseColor = .init(tint: .black)
        pbrMat.emissiveColor = .init(color: color)
        pbrMat.emissiveIntensity = 2
        mat = pbrMat
      }
      else {
        mat = UnlitMaterial(color: color)
      }
      
      super.init()
      
      /// `name` inherits from `Entity` class.
      /// `model` inherits from `HasModel` protocol.
      self.name = name
      self.model = ModelComponent(
        mesh: .generatePlane(width: 1, depth: 1), materials: [mat]
      )
      
      /// Refer: The comments of `Alignment`.
      switch alignment {
        case .v:
          self.scale = [Segment.thickness, 1, Segment.length]
        case .h:
          self.scale = [Segment.length, 1, Segment.thickness]
      }
    }
    
    required init() {
      fatalError("init() has not been implemented")
    }
    
    // MARK: - Methods for the open / close square animation.
    var openDirection: Direction {
      switch (corner, alignment) {
        case (.tl, .h): return .left
        case (.tl, .v): return .up
        case (.tr, .h): return .right
        case (.tr, .v): return .up
        case (.bl, .h): return .left
        case (.bl, .v): return .down
        case (.br, .h): return .right
        case (.br, .v): return .down
      }
    }
    
    /// Animate the square from close to open.
    func open() {
      if alignment == .h {
        self.scale[0] = Segment.openLength
      }
      else {
        self.scale[2] = Segment.openLength
      }
      
      let offset = Segment.length / 2 - Segment.openLength / 2
      updatePosition(offset: offset, direction: openDirection)
    }
    
    /// Animate the square from open to close.
    func close() {
      if alignment == .h {
        self.scale[0] = Segment.length
      }
      else {
        self.scale[2] = Segment.length
      }
      
      let offset = Segment.length / 2 - Segment.openLength / 2
      updatePosition(offset: offset, direction: openDirection.reversed)
    }
    
    func updatePosition(offset: Float, direction: Direction) {
      switch direction {
        case .up:
          position.z -= offset
        case .down:
          position.z += offset
        case .left:
          position.x -= offset
        case .right:
          position.x += offset
      }
    }
  }
}
