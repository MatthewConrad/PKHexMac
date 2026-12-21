//
//  PersonalTable.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 7/15/24.
//

import Foundation

struct PersonalTables {
    static let yellow: PersonalTable1 = PersonalTable1(data: getTable("y"))
    static let redBlue: PersonalTable1 = PersonalTable1(data: getTable("rb"))
    
    private static func getTable(_ game: String) -> Data {
        fatalError("not implemented!")
    }
    
    private func populateGen3Tutors() {}
    
    init() {
        populateGen3Tutors()
    }
}
