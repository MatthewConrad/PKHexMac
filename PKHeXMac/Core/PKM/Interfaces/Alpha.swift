//
//  Alpha.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/4/24.
//

import Foundation

protocol AlphaReadable {
    var isAlpha: Bool { get }
}

protocol Alpha: AlphaReadable {
    var isAlpha: Bool { get set }
}
