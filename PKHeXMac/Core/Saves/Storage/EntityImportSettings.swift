//
//  EntityImportSettings.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

/// Option to enable/disable conditional updates when adapting or importing to a save file.
enum EntityImportOption: UInt8 {
    case UseDefault,
         Enable,
         Disable
}

struct EntityImportSettings {
    let updateToSaveFile: EntityImportOption
    let updatePokedex: EntityImportOption
    let updateRecord: EntityImportOption

    static let defaultSettings: EntityImportSettings = .init(updateToSaveFile: .UseDefault, updatePokedex: .UseDefault, updateRecord: .UseDefault)

    static let none: EntityImportSettings = .init(updateToSaveFile: .Disable, updatePokedex: .Disable, updateRecord: .Disable)

    static let all: EntityImportSettings = .init(updateToSaveFile: .Enable, updatePokedex: .Enable, updateRecord: .Enable)
}
