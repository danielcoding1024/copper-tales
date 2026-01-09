//
//  NavigationBarView.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/30.
//

import SwiftUI

struct CTNavigationBarView: View {
  @Environment(CTPlacementSettings.self) var placementSettings
  @Binding var currentView: CurrentView
  
  init(currentView: Binding<CurrentView>) {
    self._currentView = currentView
  }
  
  var body: some View {
    ZStack {
      VStack(spacing: 0) {
        RoundedTopRectangle(cornerRadius: 20)
          .foregroundStyle(Color.navBg)
          .padding(.horizontal, 30)
          .frame(height: 16)
        
        RoundedTopRectangle(cornerRadius: 30)
          .foregroundStyle(Color.navBg)
          .frame(height: 76)
      }
      
      HStack {
        Image("Logo")
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 176)
        
        Spacer()
        
        makeNavButton(action: {}, icon: "Journey", label: "Journey")
          .padding(.trailing, 60)
        
        makeNavButton(action: {
          placementSettings.player?.pause()
          placementSettings.player?.seek(to: .zero)
        }, icon: "Profile", label: "Profile")
      }
      .padding(.horizontal, 40)
    }
  }
  
  func makeNavButton(
    action: @escaping () -> Void,
    icon: String,
    label: String
  ) -> some View {
    Button(action: {
      currentView = CurrentView(rawValue: icon) ?? CurrentView(rawValue: "Journey")!
      action()
    }, label: {
      VStack(spacing: 0) {
        Image(currentView.rawValue == icon ? icon + "Selected" : icon)
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 52, height: 52)
        
        Text(label)
          .foregroundStyle(Color.buttonTextDark)
          .fontWeight(currentView.rawValue == icon ? Font.Weight.bold : Font.Weight.regular)
          .bold()
      }
    })
  }
}

#Preview {
  @Previewable @State var currentView = CurrentView.journey
  CTNavigationBarView(currentView: $currentView)
    .background(Color.brown)
}
