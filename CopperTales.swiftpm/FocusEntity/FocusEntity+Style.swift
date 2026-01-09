//
//  FocusEntity+Style.swift
//  PumpItUp
//
//  Created by bx11 on 2024/8/17.
//

import RealityKit

/// The classic focus node style: a fixed color square.
internal struct ClassicStyle {
  let color: Material.Color
}

///
/// An alternative focus node style.
///
/// Some notes about `MaterialColorParameter`
/// * Purpose: MaterialColorParameter is a type used to define parameters for
///   color-related properties within a material. It allows more complex definitions,
///   including textures, colors, and other properties.
///
/// * Usage: It is used when you need to specify not just a simple color, but
///   potentially a texture or other more complex color parameter. For example,
///   you might use it when setting the base color, metallic, roughness,
///   or any other property that can accept a texture or color as an input.
///
/// * Flexibility: It provides greater flexibility because it can encapsulate more
///   than just a color—it can represent a combination of a color and a texture.
///
internal struct ColoredStyle {
  // Color when tracking the surface of a known surface.
  let onColor: MaterialColorParameter
  
  // Color when FocusEntity is tracking, but the exact surface isn't known.
  let offColor: MaterialColorParameter
  
  // Color when FocusEntity is unable to find a plane or estimate a place.
  let nonTrackingColor: MaterialColorParameter
  
  // Mesh for FocusEntity, default to a 0.1m square plane.
  var mesh: MeshResource
}
