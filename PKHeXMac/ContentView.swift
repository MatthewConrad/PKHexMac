//
//  ContentView.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import SwiftUI

struct ContentView: View {
    enum AppArea: String, CaseIterable, Identifiable {
        case trainer = "Trainer Info"
        case party = "Party"
        case boxes = "Boxes"
        case items = "Items"
        
        var id: AppArea { self }
    }
    
    @State private var selectedItem: AppArea? = .party
    @Environment(Sav1.self) private var redSave
    @Environment(GameStrings.self) private var gameStrings
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selectedItem) {
                ForEach(AppArea.allCases) { area in
                    NavigationLink(area.rawValue, value: area)
                }
            }
            
        } detail: {
            if let area = selectedItem {
                switch area {
                case .items:
                    ItemsView(bag: redSave.inventory)
                default:
                    VStack {
                        Text(area.rawValue)
                        Text("\(redSave.OT)")
                        
                        ForEach(0 ..< 6) { index in
                            Text("\(redSave.getPartySlot(index: index).species) - \(redSave.getPartySlot(index: index).species.rawValue)")
                        }
                    }
                }
            } else {
                Text("Pick something")
            }
        }
    }
}

#Preview {
    ContentView()
}
