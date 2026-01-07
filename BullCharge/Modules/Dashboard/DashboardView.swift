//
//  DashboardView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var showGoalSelector = false
    @State private var showDailyCheckIn = false
    @State private var selectedGoalForCheckIn: Goal?
    @State private var showVictory = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Счётчик дней или сумма
                    if let primaryGoal = viewModel.primaryGoal {
                        VStack(spacing: 8) {
                            Text(primaryGoal.title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.colorWarning)
                            
                            if let daysRemaining = primaryGoal.daysRemaining {
                                Text("\(daysRemaining) days remaining")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                            } else {
                                Text("\(Int(primaryGoal.currentCharge))/\(Int(primaryGoal.targetAmount))")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.top, 20)
                    }
                    
                    // Бык
                    BullChargeView(animationEngine: viewModel.animationEngine)
                        .frame(height: 300)
                        .onTapGesture {
                            if viewModel.totalProgress >= 1.0 {
                                triggerBreakthrough()
                            }
                        }
                    
                    // Кнопка сегодняшнего заряда
                    Button(action: {
                        if viewModel.activeGoals.count > 1 {
                            showGoalSelector = true
                        } else if let primaryGoal = viewModel.primaryGoal {
                            showDailyCheckIn = true
                        }
                    }) {
                        HStack {
                            Image(systemName: "bolt.fill")
                            Text("Charge Today")
                        }
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.colorEnergy)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.5)
                            .onEnded { _ in
                                showGoalSelector = true
                            }
                    )
                    
                    // Список активных целей
                    if !viewModel.activeGoals.isEmpty {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(viewModel.activeGoals) { goal in
                                    GoalProgressCard(goal: goal)
                                        .onTapGesture {
                                            selectedGoalForCheckIn = goal
                                            showDailyCheckIn = true
                                        }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    } else {
                        VStack(spacing: 16) {
                            Text("No active goals")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white.opacity(0.6))
                            
                            NavigationLink("Create Your First Goal") {
                                GoalCreatorView()
                                    .onDisappear {
                                        viewModel.loadData()
                                    }
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.colorEnergy)
                        }
                        .padding()
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Bull Charge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        NavigationLink(destination: StatisticsView()) {
                            Label("Statistics", systemImage: "chart.bar.fill")
                        }
                        NavigationLink(destination: AchievementsView()) {
                            Label("Achievements", systemImage: "trophy.fill")
                        }
                        NavigationLink(destination: ChallengesView()) {
                            Label("Challenges", systemImage: "flag.fill")
                        }
                        Divider()
                        NavigationLink(destination: SettingsView()) {
                            Label("Settings", systemImage: "gearshape.fill")
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .foregroundColor(.colorWarning)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: GoalListView()) {
                        Image(systemName: "list.bullet")
                            .foregroundColor(.colorWarning)
                    }
                }
            }
            .onAppear {
                viewModel.loadData()
            }
            .sheet(isPresented: $showGoalSelector) {
                GoalSelectorView(goals: viewModel.activeGoals) { goal in
                    selectedGoalForCheckIn = goal
                    showDailyCheckIn = true
                }
            }
            .sheet(isPresented: $showDailyCheckIn) {
                if let goal = selectedGoalForCheckIn ?? viewModel.primaryGoal {
                    DailyCheckInView(goal: goal) {
                        viewModel.loadData()
                        selectedGoalForCheckIn = nil
                    }
                }
            }
            .fullScreenCover(isPresented: $showVictory) {
                VictoryView(goal: viewModel.primaryGoal) {
                    showVictory = false
                    viewModel.loadData()
                }
            }
            .onChange(of: viewModel.totalProgress) { newValue in
                // Обновляем анимацию быка при изменении прогресса
                viewModel.animationEngine.updateProgress(newValue)
                
                // Проверяем завершение цели
                if newValue >= 1.0 && !showVictory {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showVictory = true
                    }
                }
            }
            .onChange(of: viewModel.activeGoals.count) { _ in
                // Обновляем данные при изменении количества целей
                viewModel.loadData()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                // Обновляем данные при возврате в приложение
                viewModel.loadData()
            }
        }
    }
    
    private func triggerBreakthrough() {
        viewModel.animationEngine.triggerBreakthrough()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showVictory = true
        }
    }
}

// MARK: - Goal Progress Card

struct GoalProgressCard: View {
    let goal: Goal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(Int(goal.progress * 100))%")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.colorWarning)
            }
            
            // Прогресс-бар
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Фон
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.colorDanger.opacity(0.3))
                        .frame(height: 8)
                    
                    // Заполнение
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.colorEnergy)
                        .frame(width: geometry.size.width * CGFloat(goal.progress), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - Goal Selector

struct GoalSelectorView: View {
    let goals: [Goal]
    let onSelect: (Goal) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                List {
                    ForEach(goals) { goal in
                        Button(action: {
                            onSelect(goal)
                            dismiss()
                        }) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(goal.title)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("\(Int(goal.progress * 100))%")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.colorEnergy)
                            }
                            .padding(.vertical, 8)
                        }
                        .listRowBackground(Color.colorDanger.opacity(0.1))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Select Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.colorWarning)
                }
            }
        }
    }
}

