//
//  AchievementsView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct AchievementsView: View {
    @StateObject private var viewModel = AchievementsViewModel()
    @State private var selectedCategory: AchievementCategory?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Уровень пользователя
                        UserLevelCard(level: viewModel.userLevel, streak: viewModel.currentStreak)
                        
                        // Достижения
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Achievements")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            ForEach(AchievementCategory.allCases, id: \.self) { category in
                                AchievementCategorySection(
                                    category: category,
                                    achievements: viewModel.getAchievementsByCategory(category)
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.loadData()
            }
            .alert("Achievement Unlocked!", isPresented: $viewModel.showNewAchievement) {
                Button("Awesome!") { }
            } message: {
                if let achievement = viewModel.newAchievement {
                    Text("\(achievement.title)\n\(achievement.description)")
                }
            }
        }
    }
}

struct UserLevelCard: View {
    let level: UserLevel
    let streak: Int
    
    var body: some View {
        VStack(spacing: 16) {
            Text(level.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.colorWarning)
            
            Text("Level \(level.level)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
            
            // Прогресс до следующего уровня
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("XP: \(level.currentXP) / \(level.xpForNextLevel)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("Total: \(level.totalXP)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.colorDanger.opacity(0.3))
                            .frame(height: 12)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.colorEnergy)
                            .frame(width: geometry.size.width * CGFloat(level.progress), height: 12)
                    }
                }
                .frame(height: 12)
            }
            
            // Стрик
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.colorWarning)
                Text("\(streak) day streak")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(16)
    }
}

struct AchievementCategorySection: View {
    let category: AchievementCategory
    let achievements: [Achievement]
    
    var categoryTitle: String {
        switch category {
        case .goals: return "Goals"
        case .streaks: return "Streaks"
        case .consistency: return "Consistency"
        case .milestones: return "Milestones"
        case .special: return "Special"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(categoryTitle)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.colorWarning)
                .padding(.horizontal)
            
            ForEach(achievements) { achievement in
                AchievementRow(achievement: achievement)
            }
        }
    }
}

struct AchievementRow: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.colorEnergy : Color.colorDanger.opacity(0.3))
                    .frame(width: 50, height: 50)
                
                Image(systemName: achievement.iconName)
                    .font(.system(size: 24))
                    .foregroundColor(achievement.isUnlocked ? .white : .white.opacity(0.5))
            }
            
            // Информация
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text(achievement.description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                
                // Прогресс
                if !achievement.isUnlocked {
                    HStack {
                        Text("\(achievement.currentProgress) / \(achievement.requirement)")
                            .font(.system(size: 12))
                            .foregroundColor(.colorEnergy)
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.colorDanger.opacity(0.3))
                                    .frame(height: 4)
                                
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.colorEnergy)
                                    .frame(width: geometry.size.width * CGFloat(achievement.progress), height: 4)
                            }
                        }
                        .frame(height: 4)
                    }
                } else {
                    Text("Unlocked!")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.colorEnergy)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

extension AchievementCategory: CaseIterable {
    static var allCases: [AchievementCategory] {
        return [.goals, .streaks, .consistency, .milestones, .special]
    }
}

