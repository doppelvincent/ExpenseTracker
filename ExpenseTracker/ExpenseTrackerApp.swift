//
//  ExpenseTrackerApp.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 14.07.24.
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct ExpenseTrackerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Expense.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    private let notificationRouter = NotificationRouter()

    init() {
        // Must be set before launch finishes so a cold-start tap is delivered.
        UNUserNotificationCenter.current().delegate = notificationRouter
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(notificationRouter)
        }
        .modelContainer(sharedModelContainer)
    }
}
