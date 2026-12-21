//
//  StringConverter.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/23/26.
//

import Foundation

/// Interface for converting between byte arrays and strings.
/// - remark Implementations vary across ``EntityContext`` for different string encodings
/// - remark Originally `IStringConverter`
protocol StringConvertable {
    
    /// Reads a string from a byte array.
    func getString(data: [UInt8]) -> String;
    
    /// Loads a string character by character into the `text` array until a terminator is found or the end of the buffer is reached.
    func loadString(data: [UInt8], text: [Character]) -> Int
    
    /// Converts a string to a byte array.
    func setString(data: [UInt8], text: [Character], length: Int, option: StringConverterOption)
}


