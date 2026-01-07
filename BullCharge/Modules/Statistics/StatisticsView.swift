//
//  StatisticsView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI
import Charts

struct StatisticsView: View {
    @StateObject private var viewModel = StatisticsViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                if let stats = viewModel.statistics {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Основная статистика
                            StatsOverviewCard(statistics: stats)
                            
                            // График прогресса
                            ProgressChartCard(progress: viewModel.selectedPeriod == .week ? stats.weeklyProgress : stats.monthlyProgress)
                            
                            // Детальная статистика
                            DetailedStatsCard(statistics: stats)
                        }
                        .padding()
                    }
                } else {
                    ProgressView()
                        .tint(.colorEnergy)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.loadStatistics()
            }
        }
    }
}

struct StatsOverviewCard: View {
    let statistics: Statistics
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Overview")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                StatCard(title: "Total Goals", value: "\(statistics.totalGoals)", icon: "target")
                StatCard(title: "Completed", value: "\(statistics.completedGoals)", icon: "checkmark.circle.fill")
                StatCard(title: "Current Streak", value: "\(statistics.currentStreak)", icon: "flame.fill")
                StatCard(title: "Total Saved", value: "$\(Int(statistics.totalAmountSaved))", icon: "dollarsign.circle.fill")
            }
        }
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(16)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.colorEnergy)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(12)
    }
}

struct ProgressChartCard: View {
    let progress: [DailyProgress]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Progress Chart")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            // Простой график прогресса
            GeometryReader { geometry in
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(progress.indices, id: \.self) { index in
                        let day = progress[index]
                        VStack {
                            Spacer()
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(day.completed ? Color.colorEnergy : Color.colorDanger.opacity(0.3))
                                .frame(width: max(geometry.size.width / CGFloat(progress.count) - 4, 8))
                                .frame(height: day.totalGoals > 0 ? 
                                       geometry.size.height * CGFloat(day.goalsCompleted) / CGFloat(day.totalGoals) :
                                       geometry.size.height * 0.1)
                        }
                    }
                }
            }
            .frame(height: 200)
        }
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(16)
    }
}

struct DetailedStatsCard: View {
    let statistics: Statistics
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Details")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            StatRow(label: "Longest Streak", value: "\(statistics.longestStreak) days")
            StatRow(label: "Average Completion", value: "\(Int(statistics.averageCompletionRate * 100))%")
            StatRow(label: "Days Tracked", value: "\(statistics.totalDaysTracked)")
            StatRow(label: "Active Goals", value: "\(statistics.activeGoals)")
        }
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(16)
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.colorEnergy)
        }
    }
}

