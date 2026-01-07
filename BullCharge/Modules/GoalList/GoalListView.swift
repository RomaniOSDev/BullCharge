//
//  GoalListView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI
import Combine

struct GoalListView: View {
    @StateObject private var viewModel = GoalListViewModel()
    @State private var showCreator = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Переключатель
                    Picker("", selection: $viewModel.showCompleted) {
                        Text("Active").tag(false)
                        Text("Completed").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    
                    // Список целей
                    if viewModel.showCompleted {
                        if viewModel.completedGoals.isEmpty {
                            emptyStateView(message: "No completed goals")
                        } else {
                            goalList(goals: viewModel.completedGoals)
                        }
                    } else {
                        if viewModel.activeGoals.isEmpty {
                            emptyStateView(message: "No active goals")
                        } else {
                            goalList(goals: viewModel.activeGoals)
                        }
                    }
                }
            }
            .navigationTitle("Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showCreator = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.colorEnergy)
                    }
                }
            }
            .onAppear {
                viewModel.loadData()
            }
            .sheet(isPresented: $showCreator) {
                GoalCreatorView()
                    .onDisappear {
                        viewModel.loadData()
                    }
            }
        }
    }
    
    private func goalList(goals: [Goal]) -> some View {
        List {
            ForEach(goals) { goal in
                NavigationLink(destination: GoalDetailView(goal: goal)) {
                    GoalRowView(goal: goal)
                }
                .listRowBackground(Color.colorDanger.opacity(0.1))
            }
            .onDelete { indexSet in
                for index in indexSet {
                    viewModel.deleteGoal(goals[index])
                }
            }
        }
        .scrollContentBackground(.hidden)
    }
    
    private func emptyStateView(message: String) -> some View {
        VStack(spacing: 20) {
            Text(message)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
            
            Button("Create Goal") {
                showCreator = true
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.colorEnergy)
            .padding()
            .background(Color.colorEnergy.opacity(0.2))
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct GoalRowView: View {
    let goal: Goal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(goal.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                if goal.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.colorEnergy)
                }
            }
            
            Text("\(Int(goal.currentCharge))/\(Int(goal.targetAmount))")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.colorWarning)
            
            // Прогресс-бар
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.colorDanger.opacity(0.3))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.colorEnergy)
                        .frame(width: geometry.size.width * CGFloat(goal.progress), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(.vertical, 8)
    }
}

