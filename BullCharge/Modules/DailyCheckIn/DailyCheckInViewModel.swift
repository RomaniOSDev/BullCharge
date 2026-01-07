//
//  DailyCheckInViewModel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import Combine

@MainActor
class DailyCheckInViewModel: ObservableObject {
    @Published var selectedGoal: Goal?
    @Published var isCompleted: Bool = false
    @Published var showWarning: Bool = false
    
    private let dataService: DataServiceProtocol
    
    init(goal: Goal? = nil, dataService: DataServiceProtocol = CoreDataService()) {
        self.selectedGoal = goal
        self.dataService = dataService
        
        if let goal = goal {
            loadTodayStatus(for: goal.id)
        }
    }
    
    func loadTodayStatus(for goalId: UUID) {
        if let charge = dataService.fetchDailyCharge(goalId: goalId, date: Date()) {
            isCompleted = charge.isCompleted
        } else {
            isCompleted = false
        }
    }
    
    func saveCharge() -> Bool {
        guard let goalId = selectedGoal?.id else { return false }
        
        let success = dataService.markDailyCharge(goalId: goalId, date: Date(), isCompleted: isCompleted)
        
        if success && !isCompleted {
            showWarning = true
        }
        
        return success
    }
}

