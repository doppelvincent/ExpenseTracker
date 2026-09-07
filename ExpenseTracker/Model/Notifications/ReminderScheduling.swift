//
//  ReminderScheduling.swift
//  ExpenseTracker
//
//  Abstraction over the local-notification reminder. Keeping this behind a
//  protocol removes UNUserNotificationCenter from the view model and makes the
//  reminder flow unit-testable with a mock.
//

import Foundation

protocol ReminderScheduling {
    /// The time of day of the currently scheduled reminder, or `nil` if none is set.
    func pendingReminderTime() async -> Date?

    /// Requests authorization (if needed) and schedules a daily reminder at the
    /// given time. Returns `true` when the reminder was scheduled.
    @discardableResult
    func scheduleReminder(at time: Date) async -> Bool

    /// Cancels any pending reminder.
    func removeReminder() async
}
