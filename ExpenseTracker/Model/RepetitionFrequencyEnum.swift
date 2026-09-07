//
//  RepetitionFrequencyEnum.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 14.07.24.
//

import Foundation

enum RepetitionFrequencyEnum: String, CaseIterable, Identifiable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"

    var id: String { self.rawValue }

    /// The calendar step between two consecutive occurrences of this frequency.
    var dateComponents: DateComponents {
        switch self {
        case .daily:
            return DateComponents(day: 1)
        case .weekly:
            return DateComponents(weekOfYear: 1)
        case .monthly:
            return DateComponents(month: 1)
        case .yearly:
            return DateComponents(year: 1)
        }
    }
}
