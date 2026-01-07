//
//  GoalCreatorView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct GoalCreatorView: View {
    @StateObject private var viewModel = GoalCreatorViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showSuccess = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                Form {
                    Section {
                        TextField("Goal Title", text: $viewModel.title)
                            .foregroundColor(.white)
                            .onChange(of: viewModel.title) { _ in
                                viewModel.calculateEstimatedDays()
                            }
                    } header: {
                        Text("Title")
                            .foregroundColor(.colorWarning)
                    }
                    
                    Section {
                        TextField("Target Amount", text: $viewModel.targetAmount)
                            .keyboardType(.decimalPad)
                            .foregroundColor(.white)
                            .onChange(of: viewModel.targetAmount) { _ in
                                viewModel.calculateEstimatedDays()
                            }
                        
                        TextField("Daily Charge", text: $viewModel.chargePerDay)
                            .keyboardType(.decimalPad)
                            .foregroundColor(.white)
                            .onChange(of: viewModel.chargePerDay) { _ in
                                viewModel.calculateEstimatedDays()
                            }
                        
                        if viewModel.estimatedDays > 0 {
                            Text("Will take approximately \(viewModel.estimatedDays) days")
                                .font(.system(size: 14))
                                .foregroundColor(.colorEnergy)
                        }
                    } header: {
                        Text("Target")
                            .foregroundColor(.colorWarning)
                    }
                    
                    Section {
                        Toggle("Set Deadline", isOn: $viewModel.hasDeadline)
                            .foregroundColor(.white)
                        
                        if viewModel.hasDeadline {
                            DatePicker("Deadline", selection: Binding(
                                get: { viewModel.deadline ?? Date() },
                                set: { viewModel.deadline = $0 }
                            ), displayedComponents: .date)
                            .foregroundColor(.white)
                        }
                    } header: {
                        Text("Deadline")
                            .foregroundColor(.colorWarning)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.colorWarning)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Release Bull!") {
                        if viewModel.createGoal() {
                            showSuccess = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                dismiss()
                            }
                        } else {
                            // Показываем ошибку валидации с более детальными сообщениями
                            let normalizedTitle = viewModel.title.trimmingCharacters(in: .whitespacesAndNewlines)
                            
                            if normalizedTitle.isEmpty {
                                errorMessage = "Please enter a goal title"
                            } else if viewModel.targetAmount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                errorMessage = "Please enter a target amount"
                            } else if Double(viewModel.targetAmount.replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: " ", with: "")) == nil {
                                errorMessage = "Please enter a valid target amount (use numbers, e.g., 1000 or 1000.5)"
                            } else if Double(viewModel.targetAmount.replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: " ", with: "")) ?? 0 <= 0 {
                                errorMessage = "Target amount must be greater than 0"
                            } else if viewModel.chargePerDay.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                errorMessage = "Please enter a daily charge amount"
                            } else if Double(viewModel.chargePerDay.replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: " ", with: "")) == nil {
                                errorMessage = "Please enter a valid daily charge (use numbers, e.g., 10 or 10.5)"
                            } else if Double(viewModel.chargePerDay.replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: " ", with: "")) ?? 0 <= 0 {
                                errorMessage = "Daily charge must be greater than 0"
                            } else {
                                errorMessage = "Failed to create goal. Please check the console for details."
                            }
                            showError = true
                        }
                    }
                    .foregroundColor(.colorEnergy)
                    .font(.system(size: 16, weight: .bold))
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            }
        }
    }


