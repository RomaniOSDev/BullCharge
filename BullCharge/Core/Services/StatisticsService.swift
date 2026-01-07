//
//  StatisticsService.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

class StatisticsService {
    private let dataService: DataServiceProtocol
    
    init(dataService: DataServiceProtocol = CoreDataService()) {
        self.dataService = dataService
    }
    
    func calculateStatistics() -> Statistics {
        let allGoals = dataService.fetchAllGoals()
        let activeGoals = dataService.fetchActiveGoals()
        let completedGoals = dataService.fetchCompletedGoals()
        
        let totalGoals = allGoals.count
        let completedCount = completedGoals.count
        let activeCount = activeGoals.count
        
        // Рассчитываем общую сумму накоплений
        let totalAmount = completedGoals.reduce(0.0) { $0 + $1.targetAmount }
        
        // Рассчитываем стрики
        let streak = calculateCurrentStreak()
        let longestStreak = calculateLongestStreak()
        
        // Рассчитываем прогресс за неделю и месяц
        let weeklyProgress = calculateWeeklyProgress()
        let monthlyProgress = calculateMonthlyProgress()
        
        // Средний процент выполнения
        let averageCompletion = allGoals.isEmpty ? 0.0 : 
            allGoals.reduce(0.0) { $0 + $1.progress } / Double(allGoals.count)
        
        // Общее количество дней с отметками
        let totalDaysTracked = calculateTotalDaysTracked()
        
        return Statistics(
            totalGoals: totalGoals,
            completedGoals: completedCount,
            activeGoals: activeCount,
            totalDaysTracked: totalDaysTracked,
            currentStreak: streak,
            longestStreak: longestStreak,
            totalAmountSaved: totalAmount,
            averageCompletionRate: averageCompletion,
            weeklyProgress: weeklyProgress,
            monthlyProgress: monthlyProgress
        )
    }
    
    private func calculateCurrentStreak() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = calendar.startOfDay(for: Date())
        
        // Проверяем сегодня
        if hasCompletedGoalToday(date: currentDate) {
            streak = 1
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        } else {
            return 0
        }
        
        // Проверяем предыдущие дни
        while hasCompletedGoalToday(date: currentDate) {
            streak += 1
            guard let previousDate = calendar.date(byAdding: .day, value: -1, to: currentDate) else {
                break
            }
            currentDate = previousDate
        }
        
        return streak
    }
    
    private func calculateLongestStreak() -> Int {
        // Упрощенная версия - можно улучшить
        return calculateCurrentStreak() // В реальности нужно хранить историю
    }
    
    private func hasCompletedGoalToday(date: Date) -> Bool {
        let activeGoals = dataService.fetchActiveGoals()
        guard !activeGoals.isEmpty else { return false }
        
        for goal in activeGoals {
            if let charge = dataService.fetchDailyCharge(goalId: goal.id, date: date),
               charge.isCompleted {
                return true
            }
        }
        return false
    }
    
    private func calculateTotalDaysTracked() -> Int {
        let allGoals = dataService.fetchAllGoals()
        var uniqueDates = Set<String>()
        let calendar = Calendar.current
        
        for goal in allGoals {
            let charges = dataService.fetchDailyCharges(for: goal.id)
            for charge in charges {
                let dateString = calendar.startOfDay(for: charge.date).description
                uniqueDates.insert(dateString)
            }
        }
        
        return uniqueDates.count
    }
    
    private func calculateWeeklyProgress() -> [DailyProgress] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var progress: [DailyProgress] = []
        
        for i in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let activeGoals = dataService.fetchActiveGoals()
            var completedCount = 0
            
            for goal in activeGoals {
                if let charge = dataService.fetchDailyCharge(goalId: goal.id, date: date),
                   charge.isCompleted {
                    completedCount += 1
                }
            }
            
            progress.append(DailyProgress(
                date: date,
                completed: completedCount > 0,
                goalsCompleted: completedCount,
                totalGoals: activeGoals.count
            ))
        }
        
        return progress.reversed()
    }
    
    private func calculateMonthlyProgress() -> [DailyProgress] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: today)) ?? today
        var progress: [DailyProgress] = []
        
        var currentDate = startOfMonth
        while currentDate <= today {
            let activeGoals = dataService.fetchActiveGoals()
            var completedCount = 0
            
            for goal in activeGoals {
                if let charge = dataService.fetchDailyCharge(goalId: goal.id, date: currentDate),
                   charge.isCompleted {
                    completedCount += 1
                }
            }
            
            progress.append(DailyProgress(
                date: currentDate,
                completed: completedCount > 0,
                goalsCompleted: completedCount,
                totalGoals: activeGoals.count
            ))
            
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }
        
        return progress
    }
}

