//
//  ItemsView.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/29/26.
//

import SwiftUI

struct ItemsView<Bag: PlayerBag>: View {
    @Environment(GameStrings.self) var gameStrings

    var bag: Bag

    var body: some View {
        VStack {
            Text("Pouches: \(bag.pouches.count)")

            ForEach(bag.pouches) { pouch in
                Text("\(String(describing: pouch.type)) (\(pouch.count) items)")
                    .fontWeight(.bold)
                    .font(.title2)
                ForEach(pouch.items) { item in
                    if item.count > 0 {
                        Text("\(gameStrings.g1Items[item.index]) x\(item.count)")
                    }
                }
            }
        }
    }
}
