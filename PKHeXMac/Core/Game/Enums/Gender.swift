//
//  Gender.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/6/24.
//

import Foundation

/// Gender a PKM can have.
enum Gender: Int, CaseIterable {
    case male = 0,
         female = 1,
         genderless = 2

    /// Random is provided to the function for Encounter template values.
    static let random: Gender = .genderless
}
