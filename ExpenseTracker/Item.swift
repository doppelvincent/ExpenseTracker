//
//  Item.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 14.07.24.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
