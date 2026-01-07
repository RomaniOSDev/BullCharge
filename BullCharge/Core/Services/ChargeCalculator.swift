//
//  ChargeCalculator.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

class ChargeCalculator {
    static func calculateTotalProgress(for goals: [Goal]) -> Double {
        guard !goals.isEmpty else { return 0 }
        
        // Используем взвешенный прогресс по заряду, а не средний процент
        let totalCharge = goals.reduce(0.0) { $0 + $1.currentCharge }
        let totalTarget = goals.reduce(0.0) { $0 + $1.targetAmount }
        
        guard totalTarget > 0 else { return 0 }
        
        let progress = min(totalCharge / totalTarget, 1.0)
        
        // Логирование для отладки
        print("📊 Total progress calculation:")
        print("   Total charge: \(totalCharge)")
        print("   Total target: \(totalTarget)")
        print("   Progress: \(Int(progress * 100))%")
        
        return progress
    }
    
    static func calculateTotalCharge(for goals: [Goal]) -> Double {
        return goals.reduce(0.0) { $0 + $1.currentCharge }
    }
    
    static func calculateTotalTarget(for goals: [Goal]) -> Double {
        return goals.reduce(0.0) { $0 + $1.targetAmount }
    }
    
    static func getPrimaryGoal(from goals: [Goal]) -> Goal? {
        // Возвращаем цель с наибольшим прогрессом или первую активную
        return goals
            .filter { !$0.isCompleted }
            .sorted { $0.progress > $1.progress }
            .first
    }
}

