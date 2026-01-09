//
//  Dialog.swift
//  ChopperTales
//
//  Created by bx11 on 2024/10/28.
//

import SwiftUI

struct Dialog: View {
  @Binding var content: String
  let padding: CGFloat
  
  init(content: Binding<String>, padding: CGFloat = 5) {
    self._content = content
    self.padding = padding
  }
  
  var body: some View {
    
    HStack {
      Text(content)
        .fontDesign(.rounded)
        .lineSpacing(5)
        .foregroundStyle(Color.textBody)
        .padding(padding)
      
//      Button(action: {
//        print("Play intro")
//      }, label: {
//        Image("VoiceIcon")
//          .resizable()
//          .frame(width: 60, height: 60)
//      })
    }
    
    .padding(.horizontal, 30)
    .padding(.vertical, 20)
    .frame(minHeight: 50)
    .frame(maxWidth: 700)
    .background(
      ZStack {
        RoundedDialog(r: 10)
          .stroke(Color.borderDeep, lineWidth: 2)
        
        RoundedDialog(r: 10)
          .fill(Color.contentBg)
        
        RoundedDialog(r: 10)
          .stroke(Color.borderLight)
          .padding(8)
          .shadow(radius: 2)
      }
    )
  }
}

#Preview {
  @Previewable @State var content = "Welcome to ChopperTales. In Chengdu, China, there is an ancient commercial street called Chunxi Road, where many copper plates tell interesting stories of historical culture. Today, I’ll take you to experience the two that impressed me the most."
  
  Dialog(content: $content)
}
