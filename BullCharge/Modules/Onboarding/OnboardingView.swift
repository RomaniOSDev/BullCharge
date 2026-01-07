//
//  OnboardingView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    
    var onComplete: () -> Void = {}
    
    var body: some View {
        ZStack {
            Color.colorPit
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                OnboardingPage(
                    title: "Charge Your Bull",
                    description: "Set financial goals and track your progress daily. Each day you complete your goal, you charge the bull with energy.",
                    imageName: "bolt.fill",
                    pageIndex: 0
                )
                .tag(0)
                
                OnboardingPage(
                    title: "Track Your Progress",
                    description: "Watch your bull charge up as you complete goals. The more consistent you are, the stronger your bull becomes.",
                    imageName: "chart.line.uptrend.xyaxis",
                    pageIndex: 1
                )
                .tag(1)
                
                OnboardingPage(
                    title: "Achieve Your Goals",
                    description: "Complete challenges, earn achievements, and level up. Stay motivated with streaks and rewards.",
                    imageName: "trophy.fill",
                    pageIndex: 2
                )
                .tag(2)
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            VStack {
                Spacer()
                
                HStack {
                    if currentPage > 0 {
                        Button(action: {
                            withAnimation {
                                currentPage -= 1
                            }
                        }) {
                            Text("Back")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                                .padding()
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        if currentPage < 2 {
                            withAnimation {
                                currentPage += 1
                            }
                        } else {
                            // Завершаем онбординг
                            withAnimation {
                                isPresented = false
                            }
                            onComplete()
                        }
                    }) {
                        Text(currentPage < 2 ? "Next" : "Get Started")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: currentPage > 0 ? .infinity : .infinity)
                            .padding()
                            .background(Color.colorEnergy)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let description: String
    let imageName: String
    let pageIndex: Int
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Иконка или изображение
            ZStack {
                Circle()
                    .fill(Color.colorEnergy.opacity(0.2))
                    .frame(width: 200, height: 200)
                
                Image(systemName: imageName)
                    .font(.system(size: 80))
                    .foregroundColor(.colorEnergy)
            }
            
            VStack(spacing: 16) {
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(description)
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
        .padding()
    }
}

