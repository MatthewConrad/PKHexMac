//
//  StringConverterOption.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/23/26.
//

import Foundation

/// String buffer pre-formatting option.
public enum StringConverterOption: Int {
    case None,
         /// Zeroes out the entire buffer.
         clearZero,
         /// Fills the entire buffer with 0x50; used by Gen 1/2 encoding.
         clear50,
         /// Fills the entire buffer with 0x7F; used by Generation 1/2 Stadium to space over for the next line.
         clear7F,
         /// Fills the entire buffer with 0xFF; used by Generation 3-5 which use 0xFF/0xFFFF as their terminator.
         clearFF,
         /// Sets the final character of the buffer to the string terminator even if the buffer is not full.
         /// - remark: Used by Gen 5 to ensure string is null-terminated.
         clearZeroSafeTerminate
}
