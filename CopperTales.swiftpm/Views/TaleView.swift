//
//  TaleView.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/30.
//

import SwiftUI

struct TaleView: View {
  @Bindable var model = AppModel.shared
  
  var body: some View {
    VStack {
      switch model.currView {
        case .journey:
          JourneyView()
        case .profile:
          ProfileView()
        default:
          JourneyView() // Actually, we don't reach here.
      }
      
      Spacer()
      
      CTNavigationBarView(currentView: $model.currView)
    }
    .background(
      Image(model.currView == .profile ? "WelcomeBg" : "MapBg")
        .resizable()
        .aspectRatio(contentMode: .fill)
        .ignoresSafeArea()
    )
    .ignoresSafeArea(.all, edges: .bottom)
  }
}

#Preview {
  TaleView()
    .modelContainer(CTAchievementModel.preview)
}
