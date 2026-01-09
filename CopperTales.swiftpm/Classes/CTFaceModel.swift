//
//  CTFaceModel.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/19.
//

class CTFaceModel {
  let name: String
  let leftEye: String
  let rightEye: String
  let mouth: String
  let face: String
  
  init(name: String, leftEye: String, rightEye: String, mouth: String, face: String) {
    self.name = name
    self.leftEye = leftEye
    self.rightEye = rightEye
    self.mouth = mouth
    self.face = face
  }
  
  @MainActor @preconcurrency required init() {
    fatalError("init() has not been implemented")
  }
}

extension CTFaceModel {
  static let caocao = CTFaceModel(
    name: "CaoCao",
    leftEye: "WhiteEyeL",
    rightEye: "WhiteEyeR",
    mouth: "WhiteMouse",
    face: "WhiteFace")
  
  static let guanyu = CTFaceModel(
    name: "GuanYu",
    leftEye: "RedEyeL",
    rightEye: "RedEyeR",
    mouth: "RedMouse",
    face: "RedFace")
  
  static let baozheng = CTFaceModel(
    name: "BaoZheng",
    leftEye: "BlackEyeL",
    rightEye: "BlackEyeR",
    mouth: "BlackMouse",
    face: "BlackFace")
}
