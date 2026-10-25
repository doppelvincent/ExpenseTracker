//
//  NotificationReminderService.swift
//  ExpenseTracker
//
//  UNUserNotificationCenter-backed implementation of ReminderScheduling.
//  Uses the async/await notification APIs (no Combine, no DispatchQueue
//  callbacks). Preserves the original "expenseReminder" identifier and copy.
//

import Foundation
import UserNotifications

struct NotificationReminderService: ReminderScheduling {
    static let reminderIdentifier = "expenseReminder"

    private var identifier: String { Self.reminderIdentifier }
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    func pendingReminderTime() async -> Date? {
        let requests = await center.pendingNotificationRequests()
        guard
            let request = requests.first(where: { $0.identifier == identifier }),
            let trigger = request.trigger as? UNCalendarNotificationTrigger,
            let hour = trigger.dateComponents.hour,
            let minute = trigger.dateComponents.minute
        else {
            return nil
        }

        return Calendar.current.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: Date()
        )
    }

    @discardableResult
    func scheduleReminder(at time: Date) async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            guard granted else { return false }

            let content = UNMutableNotificationContent()
            content.title = "Add your expense now"
            content.body = "before you forget where your money has gone"
            content.sound = .default

            let calendar = Calendar.current
            var dateComponents = DateComponents()
            dateComponents.hour = calendar.component(.hour, from: time)
            dateComponents.minute = calendar.component(.minute, from: time)

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            try await center.add(request)
            return true
        } catch {
            // Permission denied or scheduling failed — the reminder stays unset
            // and the user can retry.
            return false
        }
    }

    func removeReminder() async {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
