//
//  CTPlace.swift
//  WWDC2025
//
//  Created by bx11 on 2024/10/31.
//
import Foundation

struct CTPlace: Hashable {
  let imageName: String
  let name: String
  let slogan: String
  let isOnLeft: Bool
  let offsetX: CGFloat
  let offsetY: CGFloat
  var isActive: Bool
}

struct CTPlaceModel {
  let modelName: String
  let placeName: String
  let establishedIn: String
  let story: String
  let label: String
  
  static let yaohua = CTPlaceModel(
    modelName: "YaoHuaPlate",
    placeName: "YaoHua Pastry Shop",
    establishedIn: "1944",
    story: "View the story and make a cup of SiGuaSi.",
    label: "Try it in AR"
  )
  
  static let chunxi = CTPlaceModel(
    modelName: "ChunXiPlate",
    placeName: "ChunXi Grand Stage",
    establishedIn: "1930",
    story: "View the story and try different face masks.",
    label: "Try it in AR"
  )
}
