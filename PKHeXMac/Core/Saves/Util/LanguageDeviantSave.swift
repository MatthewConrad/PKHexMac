//
//  LanguageDeviantSave.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/29/26.
//

import Foundation

/// ``SaveFile`` may behave differently for different languages due to differences in layout.
protocol LanguageDeviantSave: SaveFileRevision {
    var japanese: Bool { get }
    var korean: Bool { get }
}
