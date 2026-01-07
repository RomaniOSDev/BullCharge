//
//  GoalListViewModel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import Combine

@MainActor
class GoalListViewModel: ObservableObject {
    @Published var activeGoals: [Goal] = []
    @Published var completedGoals: [Goal] = []
    @Published var isLoading = false
    @Published var showCompleted = false
    
    private let dataService: DataServiceProtocol
    
    init(dataService: DataServiceProtocol = CoreDataService()) {
        self.dataService = dataService
    }
    
    func loadData() {
        isLoading = true
        activeGoals = dataService.fetchActiveGoals()
        completedGoals = dataService.fetchCompletedGoals()
        isLoading = false
    }
    
    func deleteGoal(_ goal: Goal) {
        _ = dataService.deleteGoal(by: goal.id)
        loadData()
    }
}

