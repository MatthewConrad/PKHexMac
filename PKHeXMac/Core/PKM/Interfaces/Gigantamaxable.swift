//
//  Gigantamaxable.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/10/24.
//

import Foundation

protocol GigantamaxReadable {
    var canGigantamax: Bool { get }
}


protocol Gigantamaxable: GigantamaxReadable {
    var canGigantamax: Bool { get set }
}
