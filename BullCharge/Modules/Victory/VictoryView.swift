//
//  VictoryView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct VictoryView: View {
    let goal: Goal?
    let onDismiss: () -> Void
    @State private var showBreakthrough = false
    @State private var offsetX: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color.colorPit
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                if showBreakthrough {
                    // Анимация прорыва
                    BullBreakthroughView()
                        .frame(height: 300)
                        .offset(x: offsetX)
                        .onAppear {
                            withAnimation(.easeOut(duration: 1.5)) {
                                offsetX = UIScreen.main.bounds.width + 200
                            }
                        }
                }
                
                VStack(spacing: 20) {
                    Text("BREAKTHROUGH!")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.colorEnergy)
                    
                    if let goal = goal {
                        Text("Goal Achieved:")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text(goal.title)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.colorWarning)
                    }
                    
                    Text("The bull has charged!")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding()
                
                Button(action: {
                    onDismiss()
                }) {
                    Text("Continue")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.colorEnergy)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 40)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showBreakthrough = true
            }
        }
    }
}

struct BullBreakthroughView: View {
    var body: some View {
        ZStack {
            // Бык в движении
            Image("bull")
                .resizable()
                .scaledToFit()
                .frame(width: 150, height: 150)
                .overlay(
                    // Эффект энергии
                    Image("bull")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                        .blendMode(.overlay)
                        .overlay(
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.colorEnergy,
                                            Color.colorEnergy.opacity(0.5),
                                            Color.clear
                                        ]),
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                                )
                        )
                )
                .overlay(
                    // Обводка
                    Image("bull")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                        .blur(radius: 2)
                        .overlay(
                            Image("bull")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 150, height: 150)
                                .blendMode(.overlay)
                        )
                        .shadow(color: Color.colorDanger, radius: 4)
                )
            
            // Эффект скорости
            ForEach(0..<5) { index in
                Circle()
                    .fill(Color.colorEnergy.opacity(0.3))
                    .frame(width: 20, height: 20)
                    .offset(x: CGFloat(index * 30) - 60, y: 0)
            }
        }
    }
}

