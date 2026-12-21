//
//  BinaryExportSetting.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/23/26.
//

import Foundation

/// Flags to control the export of binary data.
enum BinaryExportSetting: Int {
    case none,
         excludeFooter,
         excludeHeader,
         excludeFinalize
}
