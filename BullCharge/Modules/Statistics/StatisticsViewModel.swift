//
//  StatisticsViewModel.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import Combine

@MainActor
class StatisticsViewModel: ObservableObject {
    @Published var statistics: Statistics?
    @Published var isLoading = false
    @Published var selectedPeriod: StatisticsPeriod = .week
    
    private let statisticsService = StatisticsService()
    
    func loadStatistics() {
        isLoading = true
        statistics = statisticsService.calculateStatistics()
        isLoading = false
    }
}

enum StatisticsPeriod {
    case week
    case month
    case year
}

