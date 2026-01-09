//
//  CTAchievementView.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/18.
//

import SwiftUI

struct CTAchievementCard: View {
  let item: CTAchievementModel
  
  var body: some View {
    VStack(spacing: 0) {
      ZStack(alignment: .topTrailing) {
        Image(item.image)
          .resizable()
          .aspectRatio(contentMode: .fit)
          .clipShape(RoundedRectangle(cornerRadius: 12))
          .saturation(item.isFinished ? 1.0 : 0)
          .blur(radius: item.isFinished ? 0 : 5)
          .shadow(radius: 4)
        
        makeBadgeView()
          .padding(.top, 20)
          .padding(.trailing, 20)
      }
      .shadow(radius: 4)
      
      makeSeparatorView()
        .padding(.vertical, 16)
      
      VStack(alignment: .leading) {
        Text(item.title)
          .bold()
          .font(.system(size: 18))
          .padding(.bottom, 6)
        
        Text(item.content)
          .foregroundStyle(.white.opacity(0.8))
      }
      .padding(.horizontal, 8)
      
      makeSeparatorView()
        .padding(.vertical, 16)
      
      if item.isFinished {
        makeFinishedLabelView()
          .padding(.horizontal, 8)
      }
      else {
        makeActionButtonView()
          .padding(.horizontal, 8)
      }
    }
    .foregroundStyle(.white)
    .frame(maxWidth: 300)
    .padding()
    .background(Color.black.opacity(0.5))
    .mask(
      RoundedRectangle(cornerRadius: 20, style: .circular)
    )
    .overlay(
      RoundedRectangle(cornerRadius: 20, style: .circular)
        .strokeBorder(
          Color.linearGradientWCC06,
          lineWidth: 1
        )
    )
  }
  
  func makeBadgeView() -> some View {
    ZStack {
      RoundedRectangle(cornerRadius: 14)
        .rotationEffect(.degrees(45))
        .foregroundStyle(Color.linearGradientPinkBlue)
      
      Image(systemName: "trophy.fill")
        .font(.title3)
        .foregroundStyle(.yellow)
    }
    .frame(width: 44, height: 44)
    .saturation(item.isFinished ? 1.0 : 0)
  }
  
  func makeSeparatorView() -> some View {
    Rectangle()
      .foregroundStyle(.ellipticalGradient(Color.grayGradient, center: .center))
      .frame(height: 1)
  }
  
  func makeFinishedLabelView() -> some View {
    let formatter = DateFormatter()
    formatter.dateFormat = "MM/dd/yyyy"
    let finishedAt = formatter.string(from: Date())
    let label = "You unlocked it in \(finishedAt)"
    
    return HStack {
      Image(systemName: "checkmark.shield.fill")
        .font(.title3)
      Text(label)
    }
    .frame(height: 32)
    .foregroundStyle(Color.cyan.gradient)
  }
  
  func makeActionButtonView() -> some View {
    let formatter = DateFormatter()
    formatter.dateFormat = "MM/dd/yyyy"
    let finishedAt = formatter.string(from: Date())
    
    let label: String
    
    if item.isFinished {
      label = "You unlocked it in \(finishedAt)"
    }
    else {
      label = "The achievement is locked"
    }
    
    return Button(action: {}) {
      HStack {
        Image(systemName: item.isFinished ? "checkmark.shield.fill" : "lock.fill")
          .font(.title3)
        Text(label)
      }
      .padding(.vertical, 10)
      .frame(maxWidth: .infinity)
      .background(
        Color.linearGradientGG03
          .blur(radius: 2) // Adds a subtle glowing effect
      )
      .cornerRadius(100)
      .overlay(
        RoundedRectangle(cornerRadius: 100)
          .stroke(
            Color.linearGradientGG08,
            lineWidth: 1.5
          )
      )
      .frame(height: 32)
      .shadow(color: Color.black.opacity(0.2), radius: 8, x: 2, y: 2)
      .shadow(color: Color.white.opacity(0.2), radius: 8, x: -2, y: -2)
    }
    
    .buttonStyle(PlainButtonStyle())
  }
}


#Preview {
  let chunxi = CTAchievementModel(
    image: "ChunXiAchievement",
    title: "Switch face",
    content: "",
    isFinished: true,
    finishedAt: Date()
  )
  
  CTAchievementCard(item: chunxi)
    .background(
      Image("MapBg")
    )
}
