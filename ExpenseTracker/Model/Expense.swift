//
//  Expense.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 14.07.24.
//

import Foundation
import SwiftData

@Model
class Expense : Hashable, Identifiable {
    var id: UUID?
    var name: String?
    var date: Date?
    var value: Double?

    init(name: String?, date: Date?, value: Double?) {
        self.id = UUID()
        self.name = name
        self.date = date
        self.value = value
    }
}
