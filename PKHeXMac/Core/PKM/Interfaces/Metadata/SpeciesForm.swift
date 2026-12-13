//
//  SpeciesForm.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

protocol SpeciesForm {
    var species: Species { get }
    var form: Int { get }
}

protocol SpeciesFormSettable: SpeciesForm {
    var species: Species { get set }
    var form: Int { get set }
}

struct DefaultSpeciesForm: SpeciesForm {
    var species: Species
    var form: Int
}
