//
//  Contextual.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/13/26.
//

import Foundation

/// Exposes the ``EntityContext`` the data originated in.
protocol Contextual {
    var context: EntityContext { get }
}
