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
        
        NavigationSplitView {
            List(selection: $selectedItem) {
                ForEach(AppArea.allCases) { area in
                    NavigationLink {
                        VStack {
                            Text(area.rawValue)
                            Text("\(saveFile?.span.count ?? 0)")
                            Text("\(redSave.starter)")
                            Text("\(redSave.OT)")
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
