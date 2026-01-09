//
//  CTSlider.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/13.
//

import SwiftUI
import UIKit

struct CTToggle: View {
  @Binding var currentIdx: Int
  @State private var rects: [CGRect] = Array<CGRect>(repeating: .zero, count: 2)
  
  var body: some View {
    ZStack(alignment: .topLeading) {
      // The current item highlighter
      RoundedRectangle(cornerRadius: 100)
        .foregroundStyle(Material.ultraThin.opacity(0.7))
        .overlay(
          RoundedRectangle(cornerRadius: 100, style: .continuous)
            .strokeBorder(Self.gradientBorder, lineWidth: 1)
        )
        .frame(width: rects[currentIdx].size.width, height: rects[currentIdx].size.height)
        .offset(x: rects[currentIdx].minX, y: rects[currentIdx].minY)
        .animation(.easeInOut(duration: 0.4), value: currentIdx)
      
      HStack(spacing: 0) {
        ForEach(Self.items, id: \.self) { item in
          makeToggleItemView(item: item)
        }
      }
      .onPreferenceChange(CTTogglePreferenceKey.self, perform: {
        for p in $0 {
          self.rects[p.idx] = p.rect
        }
      })
    }
//    .padding(.horizontal, 30)
//    .padding(.vertical, 8)
    .background(
      makeBackgroundView()
    )
    .coordinateSpace(name: "CTToggleCoordinate")
  }
}

extension CTToggle {
  func makeToggleItemView(item: ToggleItem) -> some View {
    Button(action: {
      self.currentIdx = item.id
    }, label: {
      HStack {
        Image(systemName: item.image)
        Text(item.label).font(.headline)
      }
      .font(.title3)
      .padding(.horizontal, 20)
      .padding(.vertical, 6)
      .foregroundStyle(item.id == currentIdx ? .white.opacity(0.8) : .white.opacity(0.6))
      .background(
        GeometryReader { proxy in
          Rectangle()
            .fill(.clear)
            .preference(
              key: CTTogglePreferenceKey.self,
              value: [
                CTTogglePreferenceData(
                  idx: item.id,
                  rect: proxy.frame(in: .named("CTToggleCoordinate"))
                )
              ]
            )
        }
      )
      .padding(.horizontal, 6)
      .padding(.vertical, 3)
    })
  }
  
  func makeBackgroundView() -> some View {
    ZStack {
      // Base Rectangle
      RoundedRectangle(cornerRadius: 100)
        // Background
//        .fill(Color.black.opacity(0.6))
        .background(Material.ultraThin)
        .clipShape(RoundedRectangle(cornerRadius: 100))
        
        // Border
        .overlay(
          RoundedRectangle(cornerRadius: 100)
            .strokeBorder(Self.gradientBorder, lineWidth: 1)
        )
        // Inner shadow
        .overlay(
          RoundedRectangle(cornerRadius: 100)
            .stroke(Color.black.opacity(0.5), lineWidth: 4)
            .blur(radius: 4)
            .mask(
              RoundedRectangle(cornerRadius: 100)
                .fill(Self.gradientBackground)
            )
            .shadow(radius: 5)
        )
    }
      
  }
}

extension CTToggle {
  static let gradientBorder = LinearGradient(
    gradient: Gradient(stops: [
      Gradient.Stop(color: Color(UIColor.gray).opacity(0.8), location: 0.0),
      Gradient.Stop(color: Color.clear, location: 0.9),
      Gradient.Stop(color: Color.clear, location: 1.0)
    ]),
//    startPoint: UnitPoint(x: 0.25, y: 0),
//    endPoint: UnitPoint(x: 0.5, y: 0)
    startPoint: .topLeading,
    endPoint: .bottom
  )
  
  static let gradientBackground = LinearGradient(
      gradient: Gradient(colors: [.gray, .clear]),
      startPoint: .topLeading,
      endPoint: .bottomTrailing
  )
  
  struct ToggleItem: Hashable {
    let image: String
    let label: String
    let id: Int
  }
  
  static let items: [ToggleItem] = [
    ToggleItem(image: "trophy.fill", label: "Achievements", id: 0),
    ToggleItem(image: "list.bullet.clipboard.fill", label: "Notes", id: 1),
  ]
}


fileprivate struct CTTogglePreferenceKey: PreferenceKey {
  typealias Value = [CTTogglePreferenceData]
  
  static var defaultValue: [CTTogglePreferenceData] = []
  
  static func reduce(
    value: inout [CTTogglePreferenceData],
    nextValue: () -> [CTTogglePreferenceData]) {
    value.append(contentsOf: nextValue())
  }
}

fileprivate struct CTTogglePreferenceData: Equatable {
  let idx: Int
  let rect:CGRect
}


#Preview {
  @Previewable @State var current: Int = 0
  ZStack {
    CTToggle(currentIdx: $current)
  }
  .background(
    Image("YaoHuaPlate")
  )
}
