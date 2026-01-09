//
//  Focus+Ex.swift
//  PumpItUp
//
//  Created by bx11 on 2024/8/15.
//

import RealityKit

extension FocusEntity {
  ///
  /// The open and closed focus square consists of eight `FocusEntity.Segment`
  /// objects as follows, which can be individually animated.
  ///
  ///     s0 s1
  ///     _  _
  /// s2 |    | s3
  /// s4 |    | s5
  ///     -  -
  ///     s6 s7
  ///
  /// The four corners of the open square.
  ///
  enum Corner {
    case tl
    case tr
    case bl
    case br
  }
  
  ///
  /// `h` presents horizontal sides of the square. When drawing these sides,
  /// we use `Segment.length` as its x value and `Segment.thickness` as its
  /// z value.
  ///
  /// `v` presents vertical side of the square. When drawing these sides,
  /// we use `Segment.thickness` as its x value and `Segment.length` as its
  /// z value.
  ///
  enum Alignment {
    case h
    case v
  }
  
  /// When the focus square changes from close to open, `Direction` describes
  /// the movement direction of each segment. For example:
  /// `s0` moves to left
  /// `s1` moves to right
  ///
  /// The direction refers to the coordinate of the camera.
  enum Direction {
    case up, down, left, right
    
    var reversed: Self {
      switch self {
        case .up:
          return .down
        case .down:
          return .up
        case .left:
          return .right
        case .right:
          return .left
      }
    }
  }
}
