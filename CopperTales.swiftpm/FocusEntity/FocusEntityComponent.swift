//
//  FocusEntityComponent.swift
//  PumpItUp
//
//  Created by bx11 on 2024/8/16.
//
import UIKit

#if !os(macOS)
import ARKit
#endif

import RealityKit

///
/// `Component`: A representation of a **geometry** or a **behavior** that you apply to an entity.
/// In FocusEntity, a `Component` is a square.
///
struct FocusEntityComponent: Component {
  let style: Style
  
  var segments: [FocusEntity.Segment] = []
  
  var isOpen = true
  
  #if !os(macOS)
  var allowedRaycasts = [
    ARRaycastQuery.Target.existingPlaneGeometry,
    ARRaycastQuery.Target.estimatedPlane
  ]
  #endif
  
  init(style: Style) {
    self.style = style
  }
}

extension FocusEntityComponent {
  // MARK: - Configuration
  static let defaultColor = UIColor.systemYellow
  static let defaultPlane = MeshResource.generatePlane(width: 0.1, depth: 0.1)
  
  static let classic = FocusEntityComponent(style: .classic())
  static let colored = FocusEntityComponent(style: .colored())
}

extension FocusEntityComponent {
  // MARK: - Embeded entity styles
  enum Style {
    case classic(color: Material.Color = FocusEntityComponent.defaultColor)
    case colored(
      onColor: MaterialColorParameter = .color(.green),
      offColor: MaterialColorParameter = .color(.orange),
      nonTrackingColor: MaterialColorParameter = .color(
        Material.Color.red.withAlphaComponent(0.2)
      ),
      mesh: MeshResource = FocusEntityComponent.defaultPlane
    )
  }
  
  var classicStyle: ClassicStyle? {
    switch self.style {
      case .classic(let color):
        return ClassicStyle(color: color)
      default:
        return nil
    }
  }
  
  var coloredStyle: ColoredStyle? {
    switch self.style {
      case .colored(let onColor, let offColor, let nonTrackingColor, let mesh):
        return ColoredStyle(
          onColor: onColor, offColor: offColor, nonTrackingColor: nonTrackingColor, mesh: mesh
        )
      default:
        return nil
    }
  }
}
