//
//  ProfileView.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/30.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
  @Environment(\.modelContext) private var modelContext
  
  @Query private var achievements: [CTAchievementModel]

  // 0 - achievements
  // 1 - notes
  @State var currentIdx: Int = 0
  
  var body: some View {
    GeometryReader { proxy in
      ZStack(alignment: .center) {
        if proxy.size.width >= proxy.size.height {
          makeContainerView(
            isLandscape: true,
          size: CGSize(width: proxy.size.width * 0.65, height: 420)
          )
        }
        else {
          makeContainerView(
            isLandscape: false,
            size: CGSize(width: proxy.size.width - 80, height: 420)
          )
        }
      }
      
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }
}

struct BlurTransition: Transition { var radius: CGFloat

  func body(content: Content, phase: TransitionPhase) -> some View {
    content
      .blur(radius: phase.isIdentity ? 0 : radius)
  }

}

extension Transition where Self == BlurTransition {
  static func blur(radius: CGFloat) -> Self {
    print("DD")
    return BlurTransition(radius: radius)
  }
}


extension ProfileView {
  func makeContainerView(isLandscape: Bool, size: CGSize) -> some View {
    VStack(spacing: 20) {
      CTToggle(currentIdx: $currentIdx)
      if currentIdx == 0 {
        makeAchievementCardsView()
          .padding(.horizontal)
          .frame(width: size.width)
          .frame(height: size.height)
          .transition(.move(edge: .leading).combined(with: .opacity))
      }
      else {
        makeNoteCardsView(size: size)
          .padding(.horizontal)
          .frame(width: size.width)
          .frame(height: size.height)
          .transition(.move(edge: .trailing).combined(with: .opacity))
      }
    }
    .animation(.default, value: currentIdx)
    .padding(.top, isLandscape ? 35 : 66)
    .padding(.bottom, 30)
    .background(Material.thin)
    .mask(RoundedRectangle(cornerRadius: 32, style: .circular))
    .overlay(
      RoundedRectangle(cornerRadius: 32, style: .circular)
        .strokeBorder(
          Color.linearGradientWCC06,
          lineWidth: 1
        )
    )
    .overlay(
      ZStack(alignment: .topTrailing) {
        CTAvatar(name: "Protagnist")
          .position(
            x: isLandscape ? size.width : size.width / 2,
            y: isLandscape ? 10 : 0
          )
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    )
    .shadow(radius: 10)
  }
}

extension ProfileView {
  func makeAchievementCardsView() -> some View {
    HStack(spacing: 30) {
      ForEach(achievements, id: \.self) {
        CTAchievementCard(item: $0)
      }
    }
  }
  
  func makeNoteCardsView(size: CGSize) -> some View {
    VStack(alignment: .center) {
      Text("CopperTales is created by using these great frameworks and tools.")
        .foregroundStyle(.primary)
        .bold()
        .lineLimit(2)
        .padding(.bottom, 10)
      
      HStack(alignment: .top, spacing: 0) {
        VStack(alignment: .leading) {
          ForEach(Array(stride(from: 0, to: 4, by: 1)), id: \.self) { i in
            CTNoteCard(note: AppModel.notes[i])
            
            if i != 3 {
              makeSeparatorView()
            }
          }
        }
        
        VStack(alignment: .leading) {
          ForEach(Array(stride(from: 4, to: AppModel.notes.count, by: 1)), id: \.self) { i in
            CTNoteCard(note: AppModel.notes[i])
            
            if i != AppModel.notes.count - 1 {
              makeSeparatorView()
            }
          }
        }
      }
      .padding(.vertical)
      .padding(.horizontal, 40)
      .frame(width: size.width)
    }
  }
  
  func makeSeparatorView() -> some View {
    Rectangle()
      .foregroundStyle(.ellipticalGradient(Color.grayGradient, center: .center))
      .frame(width: 350, height: 1)
  }
}

#Preview {
  ProfileView()
    .background(
      Image(
        "MapBg"
      )
    )
    .modelContainer(CTAchievementModel.preview)
}
