//
//  BasicStrings.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/7/24.
//

import Foundation

/// Protocol with minimal support for game strings.
protocol BasicStrings {
    var species: [String] { get }
    var items: [String] { get }
    var moves: [String] { get }
    var abilities: [String] { get }
    var types: [String] { get }
    var natures: [String] { get }

    /// Name an Egg has when obtained on this language
    var eggName: String { get }
}
