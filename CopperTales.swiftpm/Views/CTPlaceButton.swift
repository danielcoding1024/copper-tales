//
//  CTPlaceButton.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/31.
//

import SwiftUI

struct CTPlaceButton: View {
  let placeName: String
  let placeSlogan: String
  let isOnLeft: Bool
  let action: () -> Void
  
  var body: some View {
    Button(action: {
      action()
    }, label: {
      makeButtonLabelView()
    })
  }
  
  func makeButtonLabelView() -> some View {
    ZStack {
      Image("PlaceBtn")
        .resizable()
        .frame(width: 232, height: 72)
        .aspectRatio(contentMode: .fit)
      HStack {
        if isOnLeft {
          Image("PlaceBtnDot")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 32)
          
          VStack {
            Text("**\(placeName)**")
              .font(.system(size: 20, weight: .bold, design: .rounded))
            Text("\(placeSlogan)")
              .italic()
          }
          .foregroundStyle(Color.buttonTextLight)
          .frame(width: 150)
        }
        else {
          VStack {
            Text("**\(placeName)**")
              .font(.system(size: 20, weight: .bold, design: .rounded))
            Text("\(placeSlogan)")
              .italic()
          }
          .foregroundStyle(Color.buttonTextLight)
          .frame(width: 150)
          
          Image("PlaceBtnDot")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 32)
        }
      }
    }
  }
}

#Preview {
  CTPlaceButton(
    placeName: "YaoHua",
    placeSlogan: "Tea&Dessert",
    isOnLeft: true,
    action: {}
  )
}
