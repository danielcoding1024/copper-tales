//
//  FocusEntity+Classic.swift
//  PumpItUp
//
//  Created by bx11 on 2024/8/17.
//

extension FocusEntity {
  // MARK: - Configuration
  static let animationDuraion = 0.7
  static let scaleForClosedSquare = 0.97
  
  // MARK: - Methods
  func setupClassic(_ style: ClassicStyle) {
    ///
    ///     s0 s1
    ///     _  _
    /// s2 |    | s3
    /// s4 |    | s5
    ///     -  -
    ///     s6 s7
    ///
    let corners: [(Corner, Alignment)] = [
      (.tl, .h), (.tr, .h),
      (.tl, .v), (.tr, .v),
      (.bl, .v), (.br, .v),
      (.bl, .h), (.br, .h)
    ]
    
    self.segments = corners.enumerated().map {
      Segment(name: "s\($0)", corner: $1.0, alignment: $1.1, color: style.color)
    }
    
    let sideLength = Segment.length
    let halfSideLength = Segment.length / 2.0
    let halfThickness = Segment.thickness / 2.0
    segments[0].position += [-halfSideLength, 0, -(sideLength - halfThickness)]
    segments[1].position += [ halfSideLength, 0, -(sideLength - halfThickness)]
    
    segments[2].position += [-(sideLength - halfThickness), 0, -halfSideLength]
    segments[3].position += [ (sideLength - halfThickness), 0, -halfSideLength]
    
    segments[4].position += [-(sideLength - halfThickness), 0, halfSideLength]
    segments[5].position += [ (sideLength - halfThickness), 0, halfSideLength]
    
    segments[6].position += [-halfSideLength, 0, sideLength - halfThickness]
    segments[7].position += [ halfSideLength, 0, sideLength - halfThickness]
    
    for segment in segments {
      self.positionEntity.addChild(segment)
      segment.open()
    }
    
    self.positionEntity.scale = SIMD3<Float>(repeating: 0.2)
  }
  
  func offPlaneAnimation() {
    guard !isOpen else { return }
    
    isOpen = true
    
    for segment in segments {
      segment.open()
    }
    
    positionEntity.scale = .init(repeating: 0.17)
  }
  
  func onPlaneAnimation() {
    guard isOpen else { return }
    
    isOpen = false
    
    for segment in segments {
      segment.close()
    }
    
    positionEntity.scale = .init(repeating: 0.1)
  }
}
