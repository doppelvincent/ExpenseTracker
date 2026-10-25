//
//  NotificationRouter.swift
//  ExpenseTracker
//
//  Receives taps on the reminder notification and records that the user
//  should land on the "new expense" sheet. The tap can arrive before any view
//  exists (cold launch), so the intent is stored here until ContentView is
//  ready to consume it.
//

import Foundation
import UserNotifications

@MainActor
@Observable
final class NotificationRouter: NSObject, UNUserNotificationCenterDelegate {
    private(set) var hasPendingAddExpense = false

    func handleNotificationTap(identifier: String) {
        if identifier == NotificationReminderService.reminderIdentifier {
            hasPendingAddExpense = true
        }
    }

    /// Returns `true` once per tap, then resets.
    func consumePendingAddExpense() -> Bool {
        defer { hasPendingAddExpense = false }
        return hasPendingAddExpense
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping @Sendable () -> Void
    ) {
        let identifier = response.notification.request.identifier
        // UIKit snapshots the app right after the completion handler runs and
        // asserts the main thread, so the async variant (background executor)
        // crashes. Call the handler from the main actor instead.
        Task { @MainActor in
            handleNotificationTap(identifier: identifier)
            completionHandler()
        }
    }
}
