//
//  PlayTime.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/18/26.
//

import Foundation

struct PlayTime {
    var playedHours: Int
    var playedMinutes: Int
    var playedSeconds: Int
    var playedFrames: Int
    var hasPlayedMax: Bool
    
    var secondsToStart: Int
    var secondsToFame: Int
    
    var playTime: String {
        "\(playedHours):\(String(format: "%02d", playedMinutes)):\(String(format: "%02d", playedSeconds))"
    }
}
