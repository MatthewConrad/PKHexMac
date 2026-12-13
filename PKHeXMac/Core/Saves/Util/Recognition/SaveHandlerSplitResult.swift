

//
//  SaveHandlerSplitResult.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/23/26.
//

import Foundation

/// Represents the result of a save operation split into unique components.
/// - remark: Encapsulates data, header, and footer segments of a save operation, as well as the save handler responsible for processing.
struct SaveHandlerSplitResult {
    /// The main data segment, typically containing the core save data.
    let data: Data
    /// The header segment, which may contain metadata or other relevant information.
    let header: Data
    /// The footer segment, which may contain metadata or checksums.
    let footer: Data
    /// Save handler responsible for processing the operation.
    let handler: SaveHandler
}
