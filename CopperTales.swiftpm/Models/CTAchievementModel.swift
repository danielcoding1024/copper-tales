//
//  CTAchievement.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/15.
//

import SwiftData
import Foundation

@Model
class CTAchievementModel {
  var image: String
  var title: String
  var content: String
  var isFinished: Bool
  var finishedAt: Date
  
  init(image: String, title: String, content: String, isFinished: Bool, finishedAt: Date) {
    self.image = image
    self.title = title
    self.content = content
    self.isFinished = isFinished
    self.finishedAt = finishedAt
  }
  
  func markAsFinished(in context: ModelContext) {
    if isFinished == false {
      isFinished = true
      finishedAt = Date()
      
      do {
        try context.save()
        Logger.log("The achievement: [\(title)] was unlocked at \(finishedAt).")
      }
      catch {
        Logger.log(error.localizedDescription, level: .error)
      }
    }
  }
}

extension CTAchievementModel {
  @MainActor
  static var preview: ModelContainer {
    let container = try! ModelContainer(
      for: CTAchievementModel.self,
      configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    
    let chunxi = CTAchievementModel(
      image: "ChunXiAchievement",
      title: "Master of Masquerade",
      content: "Switch all three opera face masks in your camera in the AR game.",
      isFinished: false,
      finishedAt: Date()
    )
    
    let yaohua = CTAchievementModel(
      image: "YaoHuaAchievement",
      title: "Bottoms Up Buff",
      content: "Make a cup of SiGuaSi and place it into your camera in the AR game.",
      isFinished: true,
      finishedAt: Date()
    )
    
    container.mainContext.insert(chunxi)
    container.mainContext.insert(yaohua)
    
    try! container.mainContext.save()
    
    return container
  }
}
