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
    
    @State private var selectedItem: AppArea? = AppArea.party
    
    var body: some View {
        let saveFile = ResourceUtil.getByteTest()
        
        let redSave = Sav1(buffer: saveFile!)
        let gameStrings = GameStrings(languagePrefix: "en")
        
        NavigationSplitView {
            List(selection: $selectedItem) {
                ForEach(AppArea.allCases) { area in
                    NavigationLink {
                        VStack {
                            Text(area.rawValue)
                            Text("\(saveFile?.span.count ?? 0)")
                            Text("\(redSave.OT)")
                            
                            ForEach(0 ..< 6) { index in
                                Text("\(redSave.getPartySlot(index: index).species) - \(redSave.getPartySlot(index: index).species.rawValue)")
                            }
                            
                            Text("Pouches: \(redSave.inventory.pouches.count)")
                            
                            ForEach(redSave.inventory.pouches) { pouch in
                                Text("Pouch: \(pouch.type) (\(pouch.count) items)")
                                ForEach(pouch.items) { item in
                                    if item.count > 0 {
                                        Text("Item: \(gameStrings.g1Items[item.index] ?? "Unknown") x\(item.count)")
                                    }
                                }
                            }
                        }
                    } label: {
                        Text(area.rawValue)
                    }.tag(area.rawValue)
                }
            }
            
        } detail: {
            Text("Pick something")
        }
    }
}

#Preview {
    ContentView()
}
