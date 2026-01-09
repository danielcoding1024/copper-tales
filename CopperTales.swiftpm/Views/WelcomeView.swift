//
//  WelcomeView.swift
//  ChopperTales
//
//  Created by bx11 on 2024/10/28.
//

import SwiftUI

struct WelcomeView: View {
  @State var content = WelcomeView.label
  
  var body: some View {
    VStack {
      Image("Logo")
        .resizable()
        .aspectRatio(contentMode: .fit)
        .frame(width: 700)
        .padding(.top, 50)
      
      Spacer()
      
      Dialog(content: $content).frame(maxWidth: 800)
        .padding(.horizontal, 16)
      
      Button(action: {
        AppModel.shared.jumpToJourneyView()
      }, label: {
        ZStack {
          Image("ActionBtnBg")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 300)
          
          Text("Click to Reveal Map")
        }
        .foregroundStyle(Color.buttonTextLight)
      })
    }
    .frame(maxWidth: .infinity)
    .background(
      Image("WelcomeBg")
        .resizable()
        .aspectRatio(contentMode: .fill)
        .ignoresSafeArea()
    )
  }
}

extension WelcomeView {
  static let label = "Welcome to ChopperTales. In Chengdu, China, there is an ancient commercial street " +
    "called Chunxi Road, where many copper plates tell interesting historical stories. " +
    "Today, I’ll take you to experience the two that impressed me the most."
}

#Preview {
  WelcomeView()
}
