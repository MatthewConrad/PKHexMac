//
//  PokeSizeDetailed.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

/// Size groupings for an entity's height and weight
enum PokeSizeDetailed {
    case xxxsmall,
         xxsmall,
         xsmall,
         small,
         avg,
         large,
         xlarge,
         xxlarge,
         xxxlarge
    
    /// Compares the sizing scalar to different thresholds to determine size rating.
    static func getSizeRating(scalar: Int) -> PokeSizeDetailed {
        return if scalar == 0 {
            .xxxsmall
        } else if scalar < 25 {
            .xxsmall
        } else if scalar < 60 {
            .xsmall
        } else if scalar < 100 {
            .small
        } else if scalar <= 155 {
            .avg
        } else if scalar <= 195 {
            .large
        } else if scalar <= 230 {
            .xlarge
        } else if scalar < 255 {
            .xxlarge
        } else {
            .xxxlarge
        }
    }
}
