//
//  ContentView.swift
//  ChopperTales
//
//  Created by bx11 on 2024/10/21.
//

import SwiftUI

struct ContentView: View {
  var body: some View {
    Group {
      makeBody()
    }
    
    .animation(.default, value: AppModel.shared.currView)
  }
  
  @ViewBuilder
  func makeBody() -> some View {
    if AppModel.shared.currView == .welcome {
      WelcomeView()
        .transition(.opacity)
    }
    else {
      TaleView()
        .transition(.opacity)
    }
  }
}

#Preview {
  ContentView()
}
