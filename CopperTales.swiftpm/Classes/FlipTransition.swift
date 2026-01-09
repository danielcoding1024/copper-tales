//
//  FlipTransition.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/26.
//

import SwiftUI

struct FlipTransition: ViewModifier {
  var progress: CGFloat
  
  func body(content: Content) -> some View {
    content.rotation3DEffect(.degrees(progress * 180), axis: (0, 1, 0))
  }
}

extension AnyTransition {
  static let flip: AnyTransition = .modifier(active: FlipTransition(progress: 1), identity: FlipTransition(progress: 0))
}

struct Flip3DTransition: Transition, Animatable {
  var progress: CGFloat
  
  var animatableData: CGFloat {
    get { progress }
    set { progress = newValue }
  }

  func body(content: Content, phase: TransitionPhase) -> some View {
    content
      .opacity(phase == TransitionPhase.identity ? 1 : progress < 0 ? (-progress < 0.5 ? 1 : 0) : (progress < 0.5 ? 1 : 0))
      .rotation3DEffect(
        .degrees(phase == TransitionPhase.identity ? 0 : progress * 180),
        axis: (0, 1, 0)
      )
  }
}

extension Transition where Self == Flip3DTransition {
  static func flip() -> Self {
    Flip3DTransition(progress: 1)
  }
  
  static func reverseFlip() -> Self {
    Flip3DTransition(progress: -1)
  }
}
