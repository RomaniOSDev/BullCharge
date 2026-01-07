//
//  Achievement.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

struct Achievement: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let requirement: Int
    let currentProgress: Int
    let isUnlocked: Bool
    let unlockedDate: Date?
    let category: AchievementCategory
    
    var progress: Double {
        guard requirement > 0 else { return 1.0 }
        return min(Double(currentProgress) / Double(requirement), 1.0)
    }
}

enum AchievementCategory {
    case goals
    case streaks
    case consistency
    case milestones
    case special
}

// Предустановленные достижения
extension Achievement {
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "first_goal",
            title: "First Step",
            description: "Create your first goal",
            iconName: "star.fill",
            requirement: 1,
            currentProgress: 0,
            isUnlocked: false,
            unlockedDate: nil,
            category: .milestones
        ),
        Achievement(
            id: "week_streak",
            title: "Week Warrior",
            description: "Complete 7 days in a row",
            iconName: "flame.fill",
            requirement: 7,
            currentProgress: 0,
            isUnlocked: false,
            unlockedDate: nil,
            category: .streaks
        ),
        Achievement(
            id: "month_streak",
            title: "Unstoppable",
            description: "Complete 30 days in a row",
            iconName: "bolt.fill",
            requirement: 30,
            currentProgress: 0,
            isUnlocked: false,
            unlockedDate: nil,
            category: .streaks
        ),
        Achievement(
            id: "ten_goals",
            title: "Bull Legend",
            description: "Complete 10 goals",
            iconName: "crown.fill",
            requirement: 10,
            currentProgress: 0,
            isUnlocked: false,
            unlockedDate: nil,
            category: .goals
        ),
        Achievement(
            id: "perfect_week",
            title: "Perfect Week",
            description: "Complete all goals for 7 days",
            iconName: "checkmark.seal.fill",
            requirement: 7,
            currentProgress: 0,
            isUnlocked: false,
            unlockedDate: nil,
            category: .consistency
        ),
        Achievement(
            id: "early_bird",
            title: "Early Bird",
            description: "Complete goal before 9 AM for 5 days",
            iconName: "sunrise.fill",
            requirement: 5,
            currentProgress: 0,
            isUnlocked: false,
            unlockedDate: nil,
            category: .special
        )
    ]
}

