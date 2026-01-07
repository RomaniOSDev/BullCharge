//
//  ChallengesViewModel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class ChallengesViewModel: ObservableObject {
    @Published var activeChallenges: [Challenge] = []
    @Published var completedChallenges: [Challenge] = []
    @Published var isLoading = false
    
    @AppStorage("challenges") private var challengesData: Data = Data()
    
    init() {
        loadChallenges()
    }
    
    func loadChallenges() {
        isLoading = true
        
        // Загружаем сохраненные челленджи
        if let decoded = try? JSONDecoder().decode([Challenge].self, from: challengesData) {
            activeChallenges = decoded.filter { $0.isActive && !$0.isCompleted && !$0.isExpired }
            completedChallenges = decoded.filter { $0.isCompleted }
        }
        
        // Добавляем автоматические челленджи если их нет
        ensureWeeklyChallenge()
        ensureMonthlyChallenge()
        
        isLoading = false
    }
    
    func createChallenge(_ challenge: Challenge) {
        var allChallenges = activeChallenges + completedChallenges
        allChallenges.append(challenge)
        saveChallenges(allChallenges)
        loadChallenges()
    }
    
    func updateChallengeProgress(_ challengeId: UUID) {
        var allChallenges = activeChallenges + completedChallenges
        
        if let index = allChallenges.firstIndex(where: { $0.id == challengeId }) {
            var challenge = allChallenges[index]
            challenge.currentDays += 1
            
            if challenge.currentDays >= challenge.targetDays {
                challenge.isCompleted = true
                challenge.isActive = false
                // Награждаем XP
                GameService().addXP(200)
            }
            
            allChallenges[index] = challenge
            saveChallenges(allChallenges)
            loadChallenges()
        }
    }
    
    private func ensureWeeklyChallenge() {
        let weekly = Challenge.weeklyChallenge()
        if !activeChallenges.contains(where: { $0.id == weekly.id }) {
            activeChallenges.append(weekly)
        }
    }
    
    private func ensureMonthlyChallenge() {
        let monthly = Challenge.monthlyChallenge()
        if !activeChallenges.contains(where: { $0.id == monthly.id }) {
            activeChallenges.append(monthly)
        }
    }
    
    private func saveChallenges(_ challenges: [Challenge]) {
        if let encoded = try? JSONEncoder().encode(challenges) {
            challengesData = encoded
        }
    }
}

