//
//  PKHeXMacApp.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import SwiftUI

@main
struct PKHeXMacApp: App {
    @State private var save: Sav1 = .init(buffer: ResourceUtil.getByteTest()!)
    @State private var gameStrings: GameStrings = .init(languagePrefix: "en")

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(save)
                .environment(gameStrings)
        }
    }
}
