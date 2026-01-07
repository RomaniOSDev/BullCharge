//
//  UserLevel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation

struct UserLevel {
    let level: Int
    let currentXP: Int
    let xpForNextLevel: Int
    let totalXP: Int
    
    var progress: Double {
        guard xpForNextLevel > 0 else { return 1.0 }
        return Double(currentXP) / Double(xpForNextLevel)
    }
    
    var title: String {
        switch level {
        case 0...2:
            return "Sleeping Calf"
        case 3...5:
            return "Young Bull"
        case 6...10:
            return "Charging Bull"
        case 11...15:
            return "Power Bull"
        case 16...20:
            return "Bull Titan"
        default:
            return "Legendary Bull"
        }
    }
    
    static func calculateLevel(from totalXP: Int) -> UserLevel {
        var level = 1
        var xpNeeded = 0
        var xpForCurrentLevel = 100
        
        while xpNeeded + xpForCurrentLevel <= totalXP {
            xpNeeded += xpForCurrentLevel
            level += 1
            xpForCurrentLevel = Int(Double(xpForCurrentLevel) * 1.2) // Увеличиваем XP для следующего уровня на 20%
        }
        
        let currentXP = totalXP - xpNeeded
        
        return UserLevel(
            level: level,
            currentXP: currentXP,
            xpForNextLevel: xpForCurrentLevel,
            totalXP: totalXP
        )
    }
}

