//
//  BullChargeView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct BullChargeView: View {
    @ObservedObject var animationEngine: BullAnimationEngine
    @State private var pulseAnimation: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height) * 0.8
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            
            ZStack {
                // Фон биржевой ямы
                Color.colorPit
                    .ignoresSafeArea()
                
                // Бык - изображение из Assets
                ZStack {
                    // Основное изображение быка
                    Image("bull")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                        .opacity(bullImageOpacity)
                        .overlay(
                            // Эффект заполнения энергией снизу вверх
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.colorEnergy.opacity(0.8),
                                            Color.colorEnergy.opacity(0.4),
                                            Color.clear
                                        ]),
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                                )
                                .mask(
                                    Rectangle()
                                        .frame(height: size * CGFloat(animationEngine.chargeProgress))
                                        .offset(y: size * (1 - CGFloat(animationEngine.chargeProgress)) / 2)
                                )
                        )
                        .overlay(
                            // Обводка при высокой зарядке
                            Image("bull")
                                .resizable()
                                .scaledToFit()
                                .frame(width: size, height: size)
                                .blendMode(.overlay)
                                .opacity(animationEngine.chargeProgress >= 0.8 ? (animationEngine.chargeProgress - 0.8) * 5 : 0)
                        )
                        .offset(x: animationEngine.bearAttackOffset, y: 0)
                        .scaleEffect(bullScale)
                        .animation(.easeInOut(duration: 0.8), value: animationEngine.chargeProgress)
                        .animation(.easeInOut(duration: 0.3), value: animationEngine.bearAttackOffset)
                        .animation(.easeInOut(duration: 0.5), value: animationEngine.state)
                }
                
                // Эффект свечения вокруг быка при заряде
                if animationEngine.chargeProgress > 0 {
                    Image("bull")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size * 1.1, height: size * 1.1)
                        .blur(radius: hornBlur)
                        .opacity(hornOpacity * 0.5)
                        .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: pulseAnimation)
                }
                
                // Эффект медвежьей атаки
                if animationEngine.state == .bearAttack {
                    Circle()
                        .fill(Color.colorDanger.opacity(0.3))
                        .frame(width: size * 1.5, height: size * 1.5)
                        .scaleEffect(pulseAnimation)
                        .opacity(1 - pulseAnimation)
                }
            }
            .onAppear {
                startPulseAnimation()
            }
        }
    }
    
    private var bullImageOpacity: Double {
        // Начинаем с почти прозрачного (0.1) и проявляемся до полной видимости при прогрессе
        let baseOpacity = 0.1 + (animationEngine.chargeProgress * 0.9)
        
        switch animationEngine.state {
        case .sleeping:
            return max(0.1, baseOpacity * 0.3)
        case .charging:
            return baseOpacity
        case .readyToAttack, .breakthrough:
            return 1.0 + sin(pulseAnimation * .pi * 2) * 0.1
        case .bearAttack:
            return baseOpacity * 0.7
        }
    }
    
    private var bullScale: CGFloat {
        switch animationEngine.state {
        case .readyToAttack, .breakthrough:
            return 1.0 + sin(pulseAnimation * .pi * 2) * 0.1
        default:
            return 1.0
        }
    }
    
    private var hornOpacity: Double {
        if animationEngine.chargeProgress >= 1.0 {
            return 0.9 + sin(pulseAnimation * .pi * 2) * 0.1
        }
        return 0.5 + animationEngine.chargeProgress * 0.4
    }
    
    private var hornBlur: CGFloat {
        if animationEngine.chargeProgress >= 1.0 {
            return 5 + sin(pulseAnimation * .pi * 2) * 3
        }
        return 2
    }
    
    private func startPulseAnimation() {
        withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            pulseAnimation = 1.0
        }
    }
}


