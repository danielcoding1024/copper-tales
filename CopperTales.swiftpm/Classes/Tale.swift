//
//  ChopperTale.swift
//  ChopperTales
//
//  Created by bx11 on 2024/10/25.
//

import Foundation

class Tale {
  let name: String
  let voice: URL
  let video: String
  let model3D: URL
  
  var isFinished: Bool
  
  init(name: String, voice: URL, video: String, model3D: URL, isFinished: Bool) {
    self.name = name
    self.voice = voice
    self.video = video
    self.model3D = model3D
    self.isFinished = isFinished
  }
}
