//
//  MockReminderService.swift
//  ExpenseTrackerTests
//

import Foundation
@testable import ExpenseTracker

final class MockReminderService: ReminderScheduling, @unchecked Sendable {
    var pendingTime: Date?
    var scheduleResult = true

    private(set) var scheduledTimes: [Date] = []
    private(set) var removeCallCount = 0

    func pendingReminderTime() async -> Date? {
        pendingTime
    }

    @discardableResult
    func scheduleReminder(at time: Date) async -> Bool {
        scheduledTimes.append(time)
        if scheduleResult {
            pendingTime = time
        }
        return scheduleResult
    }

    func removeReminder() async {
        removeCallCount += 1
        pendingTime = nil
    }
}
