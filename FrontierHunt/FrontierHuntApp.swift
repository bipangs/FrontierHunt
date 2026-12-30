//
//  FrontierHuntApp.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 19/12/26.
//

import SwiftUI
import SwiftData

@main
struct FrontierHuntApp: App {
    let container: ModelContainer = {
        let schema = Schema(versionedSchema: SchemaV2.self)
        let config = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
        do{
            return try ModelContainer(for: schema, migrationPlan: FrontierHuntMigrationPlan.self, configurations: config)
        }catch{
            fatalError("Couldn't create Model Container: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
