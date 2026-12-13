//
//  SaveFileState.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/23/26.
//

import Foundation

/// Tracks information about changes to a `SaveFile`.
struct SaveFileState {
    /// Toggle determining if the save file can be exported.
    var isExportable: Bool

    /// Tracks whether save file has changed. Set manually by modifications, but is not set by all modifications.
    var isEdited: Bool = false

    init(isExportable: Bool) {
        self.isExportable = isExportable
    }
}
