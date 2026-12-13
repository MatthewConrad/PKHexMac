//
//  SaveHandler.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/23/26.
//

import Foundation;

/// Provides handling for recognizing atypical save formats.
protocol SaveHandler {
    
    /// Checks if the requested file size is one recognized by this handler.
    func isRecognized(size: Int64) -> Bool
    
    /// Tries splitting up the `input` into header/footer/data components.
    /// - returns null if not a valid save file for this handler
    func trySplit(input: Data) -> SaveHandlerSplitResult?
    
    /// Allows updating header/footer when exporting a save file.
    func finalize(input: Data) -> Void
}

struct DefaultSaveHandler: SaveHandler {
    func isRecognized(size: Int64) -> Bool {
        true
    }
    
    func trySplit(input: Data) -> SaveHandlerSplitResult? {
        SaveHandlerSplitResult(data: input, header: Data(), footer: Data(), handler: self)
    }
    
    func finalize(input: Data) {
        // no-op
    }
    
    
}
