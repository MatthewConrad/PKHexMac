//
//  RibbonStrings.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/29/26.
//

import Foundation

/// String translation utility for Ribbons.
struct RibbonStrings {
    private var ribbonNames: [String: String] = [:]

    init(lines: [String]) {
        for line in lines {
            guard let index = line.firstIndex(of: "\t") else {
                continue
            }

            let text = line.suffix(from: line.index(index, offsetBy: 1))
            let name = line.prefix(upTo: index)

            ribbonNames[String(name)] = String(text)
        }
    }

    /// Returns the display name for the corresponding Ribbon property name.
    func getNameSafe(property: String) -> String? {
        ribbonNames[property]
    }

    /// Returns the display name for the corresponding Ribbon property name.
    /// Throws an exception if name not found.
    func getName(property: String) -> String {
        guard let displayName = getNameSafe(property: property) else {
            fatalError("Could not find Ribbon property \(property)")
        }
        
        return displayName
    }
}
