//
//  PokeSize.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

enum PokeSize {
    case xsmall, small, avg, large, xlarge
    
    static func getSizeRating(scalar: Int) -> PokeSize {
        return if scalar < 0x10 {
            .xsmall
        } else if scalar < 0x30 {
            .small
        } else if scalar < 0xd0 {
            .avg
        } else if scalar < 0xf0 {
            .large
        } else {
            .xlarge
        }
    }

    static func getRandomScalar() -> Int {
        return Int.random(in: 0..<0x81) + Int.random(in: 0..<0x80)
    }

    static func getRandomScalar(size: PokeSize) -> Int {
        return if size == .xsmall {
            Int.random(in: 0..<0x10)
        } else if size == .small {
            Int.random(in: 0..<0x20) + 0x10
        } else if size == .avg {
            Int.random(in: 0..<0xa0) + 0x30
        } else if size == .large {
            Int.random(in: 0..<0x20) + 0xd0
        } else if size == .xlarge {
            Int.random(in: 0..<0x10) + 0xf0
        } else {
            PokeSize.getRandomScalar()
        }
    }
}
