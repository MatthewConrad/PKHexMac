//
//  SaveFile.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/13/26.
//

import Foundation

protocol SaveFile {
    var generation: Int { get }
    var fileExtension: String { get }
}
