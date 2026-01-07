//
//  DashboardViewModel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var activeGoals: [Goal] = []
    @Published var primaryGoal: Goal?
    @Published var totalProgress: Double = 0.0
    @Published var isLoading = false
    @Published var showBearAttack = false
    
    let animationEngine: BullAnimationEngine
    
    private let dataService: DataServiceProtocol
    
    init(dataService: DataServiceProtocol = CoreDataService(), animationEngine: BullAnimationEngine = BullAnimationEngine()) {
        self.dataService = dataService
        self.animationEngine = animationEngine
    }
    
    func loadData() {
        isLoading = true
        activeGoals = dataService.fetchActiveGoals()
        primaryGoal = ChargeCalculator.getPrimaryGoal(from: activeGoals)
        
        // Используем прогресс главной цели, если она есть, иначе средний прогресс
        let newProgress: Double
        if let primaryGoal = primaryGoal {
            newProgress = primaryGoal.progress
            print("📊 Primary goal progress: \(primaryGoal.title) - \(Int(primaryGoal.currentCharge))/\(Int(primaryGoal.targetAmount)) = \(Int(newProgress * 100))%")
        } else if !activeGoals.isEmpty {
            newProgress = ChargeCalculator.calculateTotalProgress(for: activeGoals)
            print("📊 Average progress: \(Int(newProgress * 100))%")
        } else {
            newProgress = 0.0
            print("📊 No active goals, progress: 0%")
        }
        
        // Обновляем прогресс с анимацией
        totalProgress = newProgress
        animationEngine.updateProgress(newProgress)
        
        isLoading = false
    }
    
    func markTodayCharge(for goalId: UUID, isCompleted: Bool) {
        let success = dataService.markDailyCharge(goalId: goalId, date: Date(), isCompleted: isCompleted)
        
        if success {
            let gameService = GameService()
            
            if isCompleted {
                // Начисляем XP за отметку
                gameService.addXP(gameService.getXPForAction(.dailyCheckIn))
                
                // Проверяем завершение цели
                if let goal = activeGoals.first(where: { $0.id == goalId }),
                   goal.progress >= 1.0 {
                    gameService.addXP(gameService.getXPForAction(.goalCompleted))
                }
            } else {
                // Медвежья атака
                showBearAttack = true
                animationEngine.triggerBearAttack()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.showBearAttack = false
                }
            }
            
            loadData()
        }
    }
    
    func markTodayChargeForPrimaryGoal(isCompleted: Bool) {
        guard let primaryGoal = primaryGoal else { return }
        markTodayCharge(for: primaryGoal.id, isCompleted: isCompleted)
    }
    
    func checkGoalCompletion() {
        for goal in activeGoals {
            if goal.progress >= 1.0 && !goal.isCompleted {
                // Цель завершена - будет обработано в UI
            }
        }
    }
}

