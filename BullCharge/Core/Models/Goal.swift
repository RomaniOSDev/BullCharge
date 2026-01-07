//
//  Goal.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

struct Goal: Identifiable, Hashable {
    let id: UUID
    var title: String
    var targetAmount: Double // Сумма или дни
    var currentCharge: Double
    var chargePerDay: Double // Сколько энергии даёт один день
    var deadline: Date?
    var isCompleted: Bool
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        title: String,
        targetAmount: Double,
        currentCharge: Double = 0,
        chargePerDay: Double,
        deadline: Date? = nil,
        isCompleted: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.targetAmount = targetAmount
        self.currentCharge = currentCharge
        self.chargePerDay = chargePerDay
        self.deadline = deadline
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
    
    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentCharge / targetAmount, 1.0)
    }
    
    var daysRemaining: Int? {
        guard let deadline = deadline else { return nil }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
        return max(0, days)
    }
    
    var estimatedDaysToComplete: Int {
        guard chargePerDay > 0 else { return 0 }
        let remaining = targetAmount - currentCharge
        return Int(ceil(remaining / chargePerDay))
    }
}

