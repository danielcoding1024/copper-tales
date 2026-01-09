//
//  CTPlaceBoard.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/11.
//

import SwiftUI

struct CTPlaceBoard: View {
  let model: CTPlaceModel
  let action: () -> Void
  @State var isBreath = true
  
  var body: some View {
    HStack(spacing: 10) {
      ZStack(alignment: .bottomTrailing) {
        USDZ3DView(modelName: model.modelName, size: CGSize(width: 4.25, height: 4.25))
          .frame(width: 250, height: 250)
        
        Image(systemName: "arcade.stick.and.arrow.left.and.arrow.right.outward")
          .font(.title2)
          .foregroundStyle(.white)
          .symbolEffect(.breathe, isActive: isBreath)
          .padding(.bottom, 22)
          .padding(.trailing, 12)
          .opacity(0.7)
      }
      
      VStack(alignment: .center, spacing: 20) {
        Text(model.placeName)
          .font(.title3)
          .bold()
          .foregroundStyle(Color.textBody)
        
        HStack {
          Image(systemName: "calendar")
            .foregroundStyle(Color.textBody)
          
          Text("Established in:")
            .foregroundStyle(Color.textBody)
          
          Text(model.establishedIn)
            .foregroundStyle(Color.textFocus)
            .fontWeight(.black)
        }
        
        Text(model.story)
          .lineLimit(2, reservesSpace: true)
          .foregroundStyle(Color.textBody)
          .padding(.horizontal, 8)
          .frame(width: 260)
//          .border(.green)
        
        Button(action: action, label: {
          ZStack {
            Image("ActionBtnBg")
              .resizable()
              .aspectRatio(contentMode: .fit)
              .frame(height: 60)
            
            HStack {
              Image(systemName: "arkit")
                .foregroundStyle(Color.indicatorFg)
              Text(model.label)
                .foregroundStyle(Color.indicatorFg)
            }
          }
        })
      }
    }
    .padding()
    .background(
      RoundedDialog(r: 9)
        .fill(Color.contentBg)
        .stroke(Color.borderLight, lineWidth: 1)
        .shadow(radius: 2)
    )
    .padding(8)
    .background(
      RoundedRectangle(cornerRadius: 9)
        .fill(Color.contentBg)
        .stroke(Color.borderDeep, lineWidth: 1)
        .shadow(radius: 6)
    )
  }
}

#Preview {
  CTPlaceBoard(
    model: CTPlaceModel.chunxi,
    action: {})
}
