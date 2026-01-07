//
//  Challenge.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

struct Challenge: Identifiable, Hashable, Codable {
    let id: UUID
    var title: String
    var description: String
    var startDate: Date
    var endDate: Date
    var targetDays: Int
    var currentDays: Int
    var isActive: Bool
    var isCompleted: Bool
    var reward: String?
    var participants: [UUID] // IDs участников (для будущего)
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        startDate: Date,
        endDate: Date,
        targetDays: Int,
        currentDays: Int = 0,
        isActive: Bool = true,
        isCompleted: Bool = false,
        reward: String? = nil,
        participants: [UUID] = []
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.startDate = startDate
        self.endDate = endDate
        self.targetDays = targetDays
        self.currentDays = currentDays
        self.isActive = isActive
        self.isCompleted = isCompleted
        self.reward = reward
        self.participants = participants
    }
    
    var progress: Double {
        guard targetDays > 0 else { return 0 }
        return min(Double(currentDays) / Double(targetDays), 1.0)
    }
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: Date(), to: endDate).day ?? 0
        return max(0, days)
    }
    
    var isExpired: Bool {
        return Date() > endDate
    }
}

// Предустановленные челленджи
extension Challenge {
    static func weeklyChallenge() -> Challenge {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)) ?? now
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek) ?? now
        
        return Challenge(
            title: "Weekly Power",
            description: "Complete all your goals every day this week",
            startDate: startOfWeek,
            endDate: endOfWeek,
            targetDays: 7,
            reward: "Bonus XP + 100"
        )
    }
    
    static func monthlyChallenge() -> Challenge {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) ?? now
        
        return Challenge(
            title: "Monthly Master",
            description: "Complete 25 days this month",
            startDate: startOfMonth,
            endDate: endOfMonth,
            targetDays: 25,
            reward: "Legendary Badge"
        )
    }
}

