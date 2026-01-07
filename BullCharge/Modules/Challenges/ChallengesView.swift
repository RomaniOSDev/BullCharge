//
//  ChallengesView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct ChallengesView: View {
    @StateObject private var viewModel = ChallengesViewModel()
    @State private var showCreateChallenge = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Активные челленджи
                        if !viewModel.activeChallenges.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Active Challenges")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                ForEach(viewModel.activeChallenges) { challenge in
                                    ChallengeCard(challenge: challenge)
                                }
                            }
                        }
                        
                        // Завершенные челленджи
                        if !viewModel.completedChallenges.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Completed")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                ForEach(viewModel.completedChallenges.prefix(5)) { challenge in
                                    ChallengeCard(challenge: challenge)
                                }
                            }
                        }
                        
                        if viewModel.activeChallenges.isEmpty && viewModel.completedChallenges.isEmpty {
                            VStack(spacing: 16) {
                                Text("No challenges yet")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.6))
                                
                                Button("Create Challenge") {
                                    showCreateChallenge = true
                                }
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.colorEnergy)
                                .padding()
                                .background(Color.colorEnergy.opacity(0.2))
                                .cornerRadius(12)
                            }
                            .padding()
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Challenges")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showCreateChallenge = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.colorEnergy)
                    }
                }
            }
            .sheet(isPresented: $showCreateChallenge) {
                CreateChallengeView { challenge in
                    viewModel.createChallenge(challenge)
                }
            }
            .onAppear {
                viewModel.loadChallenges()
            }
        }
    }
}

struct ChallengeCard: View {
    let challenge: Challenge
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(challenge.description)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                if challenge.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.colorEnergy)
                }
            }
            
            // Прогресс
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(challenge.currentDays) / \(challenge.targetDays) days")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.colorEnergy)
                    
                    Spacer()
                    
                    if !challenge.isCompleted {
                        Text("\(challenge.daysRemaining) days left")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.colorDanger.opacity(0.3))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(challenge.isCompleted ? Color.colorEnergy : Color.colorWarning)
                            .frame(width: geometry.size.width * CGFloat(challenge.progress), height: 8)
                    }
                }
                .frame(height: 8)
            }
            
            // Награда
            if let reward = challenge.reward {
                HStack {
                    Image(systemName: "gift.fill")
                        .foregroundColor(.colorWarning)
                    Text(reward)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.colorWarning)
                }
            }
            
            // Даты
            HStack {
                Text("Start: \(challenge.startDate, style: .date)")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Text("End: \(challenge.endDate, style: .date)")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .padding()
        .background(Color.colorDanger.opacity(0.1))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct CreateChallengeView: View {
    let onCreate: (Challenge) -> Void
    @Environment(\.dismiss) var dismiss
    
    @State private var title = ""
    @State private var description = ""
    @State private var targetDays = 7
    @State private var startDate = Date()
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var reward = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                Form {
                    Section {
                        TextField("Challenge Title", text: $title)
                            .foregroundColor(.white)
                    } header: {
                        Text("Title")
                            .foregroundColor(.colorWarning)
                    }
                    
                    Section {
                        TextField("Description", text: $description, axis: .vertical)
                            .foregroundColor(.white)
                            .lineLimit(3...6)
                    } header: {
                        Text("Description")
                            .foregroundColor(.colorWarning)
                    }
                    
                    Section {
                        Stepper("Target Days: \(targetDays)", value: $targetDays, in: 1...30)
                            .foregroundColor(.white)
                        
                        DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                            .foregroundColor(.white)
                        
                        DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                            .foregroundColor(.white)
                    } header: {
                        Text("Details")
                            .foregroundColor(.colorWarning)
                    }
                    
                    Section {
                        TextField("Reward (optional)", text: $reward)
                            .foregroundColor(.white)
                    } header: {
                        Text("Reward")
                            .foregroundColor(.colorWarning)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("New Challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.colorWarning)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        let challenge = Challenge(
                            title: title,
                            description: description,
                            startDate: startDate,
                            endDate: endDate,
                            targetDays: targetDays,
                            reward: reward.isEmpty ? nil : reward
                        )
                        onCreate(challenge)
                        dismiss()
                    }
                    .foregroundColor(.colorEnergy)
                    .font(.system(size: 16, weight: .bold))
                    .disabled(title.isEmpty || description.isEmpty)
                }
            }
        }
    }
}

