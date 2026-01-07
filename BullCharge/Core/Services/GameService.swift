//
//  GameService.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import SwiftUI

class GameService {
    private let dataService: DataServiceProtocol
    @AppStorage("userXP") private var userXP: Int = 0
    @AppStorage("achievements") private var achievementsData: Data = Data()
    
    init(dataService: DataServiceProtocol = CoreDataService()) {
        self.dataService = dataService
    }
    
    // MARK: - XP System
    
    func addXP(_ amount: Int) {
        userXP += amount
        checkLevelUp()
    }
    
    func getUserLevel() -> UserLevel {
        return UserLevel.calculateLevel(from: userXP)
    }
    
    func getXPForAction(_ action: GameAction) -> Int {
        switch action {
        case .dailyCheckIn:
            return 10
        case .goalCompleted:
            return 50
        case .streakBonus(let days):
            return days * 5
        case .perfectWeek:
            return 100
        case .challengeCompleted:
            return 200
        }
    }
    
    private func checkLevelUp() {
        // Можно добавить уведомление о повышении уровня
    }
    
    // MARK: - Achievements
    
    func getAchievements() -> [Achievement] {
        var achievements = Achievement.allAchievements
        
        // Обновляем прогресс достижений
        let stats = StatisticsService().calculateStatistics()
        
        for i in 0..<achievements.count {
            var achievement = achievements[i]
            
            switch achievement.id {
            case "first_goal":
                achievement = updateAchievement(achievement, progress: stats.totalGoals)
            case "week_streak":
                achievement = updateAchievement(achievement, progress: stats.currentStreak)
            case "month_streak":
                achievement = updateAchievement(achievement, progress: stats.currentStreak)
            case "ten_goals":
                achievement = updateAchievement(achievement, progress: stats.completedGoals)
            case "perfect_week":
                let perfectDays = stats.weeklyProgress.filter { $0.completed }.count
                achievement = updateAchievement(achievement, progress: perfectDays)
            default:
                break
            }
            
            achievements[i] = achievement
        }
        
        return achievements
    }
    
    private func updateAchievement(_ achievement: Achievement, progress: Int) -> Achievement {
        let isUnlocked = progress >= achievement.requirement
        
        return Achievement(
            id: achievement.id,
            title: achievement.title,
            description: achievement.description,
            iconName: achievement.iconName,
            requirement: achievement.requirement,
            currentProgress: progress,
            isUnlocked: isUnlocked,
            unlockedDate: isUnlocked ? (achievement.unlockedDate ?? Date()) : nil,
            category: achievement.category
        )
    }
    
    func checkAchievements() -> [Achievement] {
        let achievements = getAchievements()
        return achievements.filter { !$0.isUnlocked && $0.progress >= 1.0 }
    }
}

enum GameAction {
    case dailyCheckIn
    case goalCompleted
    case streakBonus(days: Int)
    case perfectWeek
    case challengeCompleted
}

