//
//  CTVideoEntity.swift
//  WWDC2025
//
//  Created by bx11 on 2024/12/2.
//

import Combine
import RealityKit
import AVFoundation

public class VideoEntity: Entity {
  private var player: AVPlayer?
  private var cancellable: Set<AnyCancellable> = []
  
  init(videoURL: URL) {
    super.init()
    
    setupVideoPlayer(with: videoURL)
    setupVideoPlane()
  }
  
  @MainActor @preconcurrency required init() {
    fatalError("init() has not been implemented")
  }
  
  private func setupVideoPlayer(with url: URL) {
    player = AVPlayer(url: url)
    player?.actionAtItemEnd = .pause
    player?.play()
  }
  
  private func setupVideoPlane() {
    guard let player = player else { return }
    
    let videoMat = VideoMaterial(avPlayer: player)
    var colorMat = SimpleMaterial()
    colorMat.color = .init(tint: .darkGray)
    
    let planeMesh = MeshResource.generatePlane(width: 1, depth: 0.7)
    
    let front = ModelEntity(mesh: planeMesh, materials: [videoMat])
    let back = ModelEntity(mesh: planeMesh, materials: [colorMat])
    back.transform = Transform(scale: [1, 1, -1])
    
    addChild(front)
    addChild(back)
  }
}
