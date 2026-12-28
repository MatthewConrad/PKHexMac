//
//  PersonalTable.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 7/15/24.
//

import Foundation

struct PersonalTables {
    static let yellow: PersonalTable1 = .init(data: getTable("y"))
    static let redBlue: PersonalTable1 = .init(data: getTable("rb"))

    private static func getTable(_ game: String) -> Data {
        guard let data = ResourceUtil.getBinaryResource(name: "personal_\(game)", path: "byte/personal") else {
            fatalError("Failed to get Personal Data for \(game)")
        }

        return data
    }

    private func populateGen3Tutors() {}

    init() {
        populateGen3Tutors()
    }
}
