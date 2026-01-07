//
//  DailyCheckInView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct DailyCheckInView: View {
    let goal: Goal
    let onComplete: () -> Void
    @StateObject private var viewModel: DailyCheckInViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showEnergyFlash = false
    
    init(goal: Goal, onComplete: @escaping () -> Void) {
        self.goal = goal
        self.onComplete = onComplete
        _viewModel = StateObject(wrappedValue: DailyCheckInViewModel(goal: goal))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Did you charge the bull today?")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    Text(goal.title)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.colorWarning)
                    
                    // Переключатель Да/Нет
                    HStack(spacing: 40) {
                        Button(action: {
                            viewModel.isCompleted = true
                            viewModel.showWarning = false
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: viewModel.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 50))
                                Text("Yes")
                                    .font(.system(size: 18, weight: .bold))
                            }
                            .foregroundColor(viewModel.isCompleted ? .colorEnergy : .white.opacity(0.5))
                        }
                        
                        Button(action: {
                            viewModel.isCompleted = false
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: !viewModel.isCompleted ? "xmark.circle.fill" : "circle")
                                    .font(.system(size: 50))
                                Text("No")
                                    .font(.system(size: 18, weight: .bold))
                            }
                            .foregroundColor(!viewModel.isCompleted ? .colorDanger : .white.opacity(0.5))
                        }
                    }
                    .padding()
                    
                    // Предупреждение при "Нет"
                    if viewModel.showWarning {
                        VStack(spacing: 8) {
                            Text("The bull is starving...")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.colorWarning)
                            
                            Text("Bear attack incoming!")
                                .font(.system(size: 14))
                                .foregroundColor(.colorDanger)
                        }
                        .padding()
                        .background(Color.colorWarning.opacity(0.2))
                        .cornerRadius(12)
                    }
                    
                    // Кнопка сохранения
                    Button(action: {
                        if viewModel.saveCharge() {
                            if viewModel.isCompleted {
                                showEnergyFlash = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    onComplete()
                                    dismiss()
                                }
                            } else {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                    onComplete()
                                    dismiss()
                                }
                            }
                        }
                    }) {
                        Text("Save")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.isCompleted ? Color.colorEnergy : Color.colorDanger)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
                .padding()
                
                // Вспышка энергии
                if showEnergyFlash {
                    Color.colorEnergy.opacity(0.5)
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.colorWarning)
                }
            }
        }
    }
}

