//
//  GoalCreatorViewModel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import Combine

@MainActor
class GoalCreatorViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var targetAmount: String = ""
    @Published var chargePerDay: String = ""
    @Published var deadline: Date?
    @Published var hasDeadline: Bool = false
    @Published var estimatedDays: Int = 0
    
    private let dataService: DataServiceProtocol
    
    init(dataService: DataServiceProtocol = CoreDataService()) {
        self.dataService = dataService
    }
    
    // Нормализует строку числа: убирает пробелы, заменяет запятую на точку
    private func normalizeNumberString(_ string: String) -> String {
        return string
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // Парсит Double из строки с поддержкой запятой и пробелов
    private func parseDouble(_ string: String) -> Double? {
        let normalized = normalizeNumberString(string)
        if normalized.isEmpty {
            return nil
        }
        return Double(normalized)
    }
    
    func calculateEstimatedDays() {
        guard let target = parseDouble(targetAmount),
              let charge = parseDouble(chargePerDay),
              charge > 0 else {
            estimatedDays = 0
            return
        }
        
        estimatedDays = Int(ceil(target / charge))
    }
    
    func createGoal() -> Bool {
        print("🔵 Creating goal...")
        print("   Title: '\(title)' (isEmpty: \(title.isEmpty))")
        print("   Target: '\(targetAmount)' -> normalized: '\(normalizeNumberString(targetAmount))'")
        print("   Charge per day: '\(chargePerDay)' -> normalized: '\(normalizeNumberString(chargePerDay))'")
        
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else {
            print("❌ Title is empty or contains only whitespace")
            return false
        }
        
        guard let target = parseDouble(targetAmount) else {
            print("❌ Invalid target amount: '\(targetAmount)' (cannot parse as Double)")
            return false
        }
        
        guard target > 0 else {
            print("❌ Target amount must be greater than 0, got: \(target)")
            return false
        }
        
        guard let charge = parseDouble(chargePerDay) else {
            print("❌ Invalid charge per day: '\(chargePerDay)' (cannot parse as Double)")
            return false
        }
        
        guard charge > 0 else {
            print("❌ Charge per day must be greater than 0, got: \(charge)")
            return false
        }
        
        let goal = Goal(
            title: normalizedTitle,
            targetAmount: target,
            chargePerDay: charge,
            deadline: hasDeadline ? deadline : nil
        )
        
        print("✅ Goal model created, saving to CoreData...")
        let result = dataService.createGoal(goal)
        
        if result {
            print("✅ Goal saved successfully!")
        } else {
            print("❌ Failed to save goal to CoreData")
        }
        
        return result
    }
    
    func reset() {
        title = ""
        targetAmount = ""
        chargePerDay = ""
        deadline = nil
        hasDeadline = false
        estimatedDays = 0
    }
}

