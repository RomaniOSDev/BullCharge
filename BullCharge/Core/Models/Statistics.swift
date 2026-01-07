//
//  Statistics.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

struct Statistics {
    let totalGoals: Int
    let completedGoals: Int
    let activeGoals: Int
    let totalDaysTracked: Int
    let currentStreak: Int
    let longestStreak: Int
    let totalAmountSaved: Double
    let averageCompletionRate: Double
    let weeklyProgress: [DailyProgress]
    let monthlyProgress: [DailyProgress]
}

struct DailyProgress {
    let date: Date
    let completed: Bool
    let goalsCompleted: Int
    let totalGoals: Int
}

struct WeeklyStats {
    let weekStart: Date
    let daysCompleted: Int
    let totalDays: Int
    let completionRate: Double
}

struct MonthlyStats {
    let month: Int
    let year: Int
    let daysCompleted: Int
    let totalDays: Int
    let completionRate: Double
    let totalAmount: Double
}

