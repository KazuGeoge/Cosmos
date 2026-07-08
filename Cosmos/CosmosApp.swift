//
//  CosmosApp.swift
//  Cosmos
//
//  Created by 城島一輝 on 2026/07/08.
//

import SwiftUI
import SwiftData

@main
struct CosmosApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(for: FavoriteItem.self)
    }
}
