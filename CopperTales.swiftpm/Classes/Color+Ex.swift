//
//  Color+Ex.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/28.
//
import SwiftUI

extension Color {
  init(hex: String) {
    // Remove the `#` if it exists
    let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    
    // Default values for RGB and alpha
    var int: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&int)
    let a, r, g, b: UInt64
    switch hex.count {
    case 3: // RGB (12-bit)
      (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
    case 6: // RGB (24-bit)
      (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
    case 8: // ARGB (32-bit)
      (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
    default:
      (a, r, g, b) = (255, 0, 0, 0)
    }

    self.init(
      .sRGB,
      red: Double(r) / 255,
      green: Double(g) / 255,
      blue: Double(b) / 255,
      opacity: Double(a) / 255
    )
  }
}

extension Color {
  static let borderDeep       = Color(hex: "#7A6256")
  static let borderLight      = Color(hex: "#CAB299")
  static let contentBg        = Color(hex: "#FAF7F1")
  
  static let navBg            = Color(hex: "#F1E9DC")
  
  static let textBody         = Color(hex: "#7F6154")
  static let textFocus        = Color(hex: "#CD6969")
  
  static let buttonTextLight  = Color(hex: "#F7ECD4")
  static let buttonTextDark   = Color(hex: "#7F6154")
  
  static let indicatorBg      = Color(hex: "#B24938")
  static let indicatorFg      = Color.white.opacity(0.8)
  
//  static let grayGradient = Gradient(colors: [.white.opacity(0.8), .clear])
  static let grayGradient = Gradient(colors: [Color(UIColor.lightGray), .clear])
  static let gradientPinkBlue = Gradient(colors: [.pink, .blue])
  
  static var linearGradientPinkBlue = LinearGradient(
      gradient: gradientPinkBlue,
      startPoint: .bottom,
      endPoint: .top
  )
  
  static let linearGradientGG03 = LinearGradient(
    gradient: Gradient(colors: [Color.gray.opacity(0.3), Color.gray]),
      startPoint: .topLeading,
      endPoint: .bottomTrailing
  )
  
  static let linearGradientGG08 = LinearGradient(
    gradient: Gradient(colors: [Color.gray.opacity(0.8), Color.gray]),
      startPoint: .topLeading,
      endPoint: .bottomTrailing
  )
  
  static let linearGradientWCC06 =  LinearGradient(
    gradient: Gradient(stops: [
      Gradient.Stop(color: Color(UIColor.white).opacity(0.6), location: 0.0),
      Gradient.Stop(color: Color.clear, location: 0.5),
      Gradient.Stop(color: Color.clear, location: 1.0)
    ]),
    startPoint: UnitPoint(x: 0.25, y: 0),
    endPoint: UnitPoint(x: 0.75, y: 1)
  )
  
  static let radialGradientOrange = Gradient(colors: [.white, .orange])
  
  static let linearGradientOC03 = LinearGradient(
    gradient: Gradient(colors: [Color.orange.opacity(0.3), Color.clear]),
      startPoint: .leading,
      endPoint: .trailing
  )
  
  static let linearGradientCO03 = LinearGradient(
    gradient: Gradient(colors: [Color.orange.opacity(0.3), Color.clear]),
      startPoint: .trailing,
      endPoint: .leading
  )
}
