//
//  Untitled.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/19.
//

struct Logger {
  enum Level: String {
    case info = "[CT|INFO]"
    case debug = "[CT|DEBUG]"
    case error = "[CT|ERROR]"
  }
  
  static func log(_ message: String, level: Level = .debug) {
    print("\(level.rawValue) \(message)")
  }
}
