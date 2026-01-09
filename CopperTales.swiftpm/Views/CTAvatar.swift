//
//  CTAvatar.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/15.
//

import SwiftUI

struct CTAvatar: View {
  let name: String
  static let WIDTH: CGFloat = 150
  static let WIDTH_BORDER: CGFloat = Self.WIDTH - 50
  
  var body: some View {
    Image(name)
      .resizable()
      .scaledToFit()
      .frame(width: Self.WIDTH, height: Self.WIDTH)
      .mask(
        Circle()
          .frame(width: Self.WIDTH_BORDER + 34, height: Self.WIDTH_BORDER + 34)
//          .alignmentGuide(.top) { _ in 0 } // Align the mask to the top
          .offset(y: -30)
      )
      .background(
        Circle()
          .fill(Material.ultraThin)
          .stroke(Color.yellow, lineWidth: 4)
          .frame(width: Self.WIDTH_BORDER, height: Self.WIDTH_BORDER)
          .alignmentGuide(.top) { _ in 0 }
      )
      
      .clipped()
  }
}

#Preview {
  CTAvatar(name: "Protagnist")
}
