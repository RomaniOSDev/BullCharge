//
//  DailyCharge.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

struct DailyCharge: Identifiable, Hashable {
    let id: UUID
    let date: Date
    let goalId: UUID
    var isCompleted: Bool
    
    init(
        id: UUID = UUID(),
        date: Date,
        goalId: UUID,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.date = date
        self.goalId = goalId
        self.isCompleted = isCompleted
    }
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

