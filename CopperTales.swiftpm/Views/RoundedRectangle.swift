//
//  RoundedTopRectangle.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/30.
//

import SwiftUI

struct RoundedTopRectangle: Shape {
  var cornerRadius: CGFloat
  
  func path(in rect: CGRect) -> Path {
    var path = Path()
    
    // Move to the bottom-left corner
    path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
    
    // Draw the line to the bottom-right corner
    path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
    
    // Draw the line to the top-right corner with rounded corner
    path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cornerRadius))
    path.addQuadCurve(to: CGPoint(x: rect.maxX - cornerRadius, y: rect.minY),
                      control: CGPoint(x: rect.maxX, y: rect.minY))
    
    // Draw the liQne to the top-left corner with rounded corner
    path.addLine(to: CGPoint(x: rect.minX + cornerRadius, y: rect.minY))
    path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY + cornerRadius),
                      control: CGPoint(x: rect.minX, y: rect.minY))
    
    // Close the path
    path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
    
    return path
  }
}

struct RoundedDialog: Shape {
  var r: CGFloat
  
  func path(in rect: CGRect) -> Path {
    var path = Path()
    
    path.move(to: CGPoint(x: rect.minX, y: rect.minY + 2 * r))
    
    // TL
    path.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY + r),
                      control: CGPoint(x: rect.minX, y: rect.minY + r))
    path.addQuadCurve(to: CGPoint(x: rect.minX + 2 * r, y: rect.minY),
                      control: CGPoint(x: rect.minX + r, y: rect.minY))
    
    
    path.addLine(to: CGPoint(x: rect.maxX - 2 * r, y: rect.minY))
    
    // TR
    path.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.minY + r),
                      control: CGPoint(x: rect.maxX - r, y: rect.minY))
    path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + 2 * r),
                      control: CGPoint(x: rect.maxX, y: rect.minY + r))
    
    path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 2 * r))
    
    // BR
    path.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY - r),
                      control: CGPoint(x: rect.maxX, y: rect.maxY - r))
    path.addQuadCurve(to: CGPoint(x: rect.maxX - 2 * r, y: rect.maxY),
                      control: CGPoint(x: rect.maxX - r, y: rect.maxY))
    
    path.addLine(to: CGPoint(x: rect.minX + 2 * r, y: rect.maxY))
    
    // BL
    path.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.maxY - r),
                      control: CGPoint(x: rect.minX + r, y: rect.maxY))
    path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - 2 * r),
                      control: CGPoint(x: rect.minX, y: rect.maxY - r))
    
    // Close
    path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + 2 * r))
    
    return path
  }
}
