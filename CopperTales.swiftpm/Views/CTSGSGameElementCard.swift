//
//  CTSGSGameElementCard.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/13.
//

import SwiftUI

struct CTSGSGameElementCard: View {
  @Binding var currStep: Int
  let image: String
  let step: Int
  
  @State private var position: CGSize = .zero // To track the position

  var body: some View {
    ZStack {
      Image("SiGuaSiElementBoard")
        .resizable()
        .aspectRatio(contentMode: .fit)
      
      Image(image)
        .resizable()
        .aspectRatio(contentMode: .fit)
        .padding(20)
    }
    .grayscale(currStep == step ? 0 : 1.0)
//    .offset(x: position.width, y: position.height) // Apply the offset for dragging
//    .gesture(
//      DragGesture()
//        .onChanged { gesture in
//          position = gesture.translation
//        }
//        .onEnded { _ in
//          withAnimation {
//            position = .zero
//          }
//          currStep += 1
//          if currStep > 4 {
//            currStep = 1
//          }
//        }
//    )
//    .disabled(currStep != step)
  }
}


#Preview {
  @Previewable @State var currStep = 1
  HStack {
    CTSGSGameElementCard(currStep: $currStep, image: "EmptyGlass", step: 1)
    CTSGSGameElementCard(currStep: $currStep, image: "OrangeJuice", step: 2)
    CTSGSGameElementCard(currStep: $currStep, image: "OrangePulp", step: 3)
    CTSGSGameElementCard(currStep: $currStep, image: "Straw", step: 4)
  }
  
}
