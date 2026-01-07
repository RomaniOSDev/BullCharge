//
//  ContentView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var coordinator = AppCoordinator()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some View {
        Group {
            if hasCompletedOnboarding {
                DashboardView()
                    .environmentObject(coordinator)
                    .preferredColorScheme(.dark)
                    .onAppear {
                        // Запрашиваем разрешение на уведомления
                        NotificationService.shared.requestAuthorization()
                        NotificationService.shared.scheduleDailyReminder()
                    }
            } else {
                OnboardingView(
                    isPresented: Binding(
                        get: { !hasCompletedOnboarding },
                        set: { newValue in
                            if !newValue {
                                hasCompletedOnboarding = true
                            }
                        }
                    ),
                    onComplete: {
                        hasCompletedOnboarding = true
                    }
                )
                .preferredColorScheme(.dark)
            }
        }
    }
}

#Preview {
    ContentView()
}
