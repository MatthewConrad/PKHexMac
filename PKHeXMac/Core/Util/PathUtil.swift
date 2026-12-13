//
//  PathUtil.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/25/26.
//

import Foundation

/// Logic for sanitizing file names and paths;
/// - remark: Converting raw data to file names, or trusting the data can lead to file system issues due to invalid characters.
/// - remark: Omitting additional overloads with non-string parameters because they have limited use.
enum PathUtil {
    
    static let invalidCharacters: CharacterSet = CharacterSet(charactersIn: "/\\:?%*|\"<>")
        .union(.controlCharacters)
        .union(.illegalCharacters);
    
    /// Cleans the `fileName` by removing invalid characters.
    static func cleanFileName(_ fileName: String) -> String {
        let sanitized = fileName.components(separatedBy: invalidCharacters).joined(separator: "");
        
        let trimmed = sanitized.trimmingCharacters(in: CharacterSet(charactersIn: ". "));
        
        return trimmed;
    }
}
