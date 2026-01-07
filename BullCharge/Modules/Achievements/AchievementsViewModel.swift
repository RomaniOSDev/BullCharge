//
//  AchievementsViewModel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import Combine

@MainActor
class AchievementsViewModel: ObservableObject {
    @Published var achievements: [Achievement] = []
    @Published var userLevel: UserLevel
    @Published var currentStreak: Int = 0
    @Published var isLoading = false
    @Published var showNewAchievement = false
    @Published var newAchievement: Achievement?
    
    private let gameService = GameService()
    private let statisticsService = StatisticsService()
    
    init() {
        self.userLevel = gameService.getUserLevel()
    }
    
    func loadData() {
        isLoading = true
        achievements = gameService.getAchievements()
        userLevel = gameService.getUserLevel()
        
        let stats = statisticsService.calculateStatistics()
        currentStreak = stats.currentStreak
        
        // Проверяем новые достижения
        let newAchievements = gameService.checkAchievements()
        if let firstNew = newAchievements.first {
            newAchievement = firstNew
            showNewAchievement = true
        }
        
        isLoading = false
    }
    
    func getAchievementsByCategory(_ category: AchievementCategory) -> [Achievement] {
        return achievements.filter { $0.category == category }
    }
}

