//
//  BullAnimationEngine.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import SwiftUI
import Combine

enum BullState {
    case sleeping      // 0%
    case charging      // 1-99%
    case readyToAttack // 100%
    case bearAttack    // Медвежья атака
    case breakthrough  // Прорыв
}

class BullAnimationEngine: ObservableObject {
    @Published var state: BullState = .sleeping
    @Published var chargeProgress: Double = 0.0
    @Published var pulsePhase: Double = 0.0
    @Published var bearAttackOffset: Double = 0.0
    
    func updateProgress(_ progress: Double) {
        let newProgress = max(0, min(1.0, progress))
        
        print("🔋 Updating bull progress: \(Int(newProgress * 100))%")
        print("   Current chargeProgress: \(chargeProgress)")
        print("   New progress: \(newProgress)")
        
        // Анимируем изменение прогресса
        withAnimation(.easeInOut(duration: 0.5)) {
            chargeProgress = newProgress
        }
        
        // Обновляем состояние
        if newProgress == 0 {
            state = .sleeping
        } else if newProgress >= 1.0 {
            state = .readyToAttack
        } else {
            state = .charging
        }
        
        print("   Updated state: \(state)")
    }
    
    func triggerBearAttack() {
        state = .bearAttack
        withAnimation(.easeOut(duration: 0.3)) {
            bearAttackOffset = -20
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeIn(duration: 0.3)) {
                self.bearAttackOffset = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                self.updateProgress(self.chargeProgress)
            }
        }
    }
    
    func triggerBreakthrough() {
        state = .breakthrough
    }
}

