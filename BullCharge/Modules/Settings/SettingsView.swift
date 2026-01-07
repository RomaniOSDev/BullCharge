//
//  SettingsView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI
import UIKit
import StoreKit

struct SettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("dailyReminderHour") private var dailyReminderHour = 20
    @AppStorage("dailyReminderMinute") private var dailyReminderMinute = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorPit
                    .ignoresSafeArea()
                
                Form {
                    Section {
                        Toggle("Notifications", isOn: $notificationsEnabled)
                            .foregroundColor(.white)
                            .onChange(of: notificationsEnabled) { enabled in
                                if enabled {
                                    NotificationService.shared.requestAuthorization()
                                    NotificationService.shared.scheduleDailyReminder(at: dailyReminderHour, minute: dailyReminderMinute)
                                } else {
                                    NotificationService.shared.cancelAllNotifications()
                                }
                            }
                        
                        if notificationsEnabled {
                            DatePicker("Daily Reminder", selection: Binding(
                                get: {
                                    var components = DateComponents()
                                    components.hour = dailyReminderHour
                                    components.minute = dailyReminderMinute
                                    return Calendar.current.date(from: components) ?? Date()
                                },
                                set: { date in
                                    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                                    dailyReminderHour = components.hour ?? 20
                                    dailyReminderMinute = components.minute ?? 0
                                    NotificationService.shared.scheduleDailyReminder(at: dailyReminderHour, minute: dailyReminderMinute)
                                }
                            ), displayedComponents: .hourAndMinute)
                            .foregroundColor(.white)
                        }
                    } header: {
                        Text("Notifications")
                            .foregroundColor(.colorWarning)
                    }
                    
                    Section {
                        Button(action: {
                            rateApp()
                        }) {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.colorWarning)
                                Text("Rate Us")
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.system(size: 12))
                            }
                        }
                        
                        Button(action: {
                            openPrivacyPolicy()
                        }) {
                            HStack {
                                Image(systemName: "lock.shield.fill")
                                    .foregroundColor(.colorEnergy)
                                Text("Privacy Policy")
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.system(size: 12))
                            }
                        }
                        
                        Button(action: {
                            openTerms()
                        }) {
                            HStack {
                                Image(systemName: "doc.text.fill")
                                    .foregroundColor(.colorDanger)
                                Text("Terms of Service")
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.system(size: 12))
                            }
                        }
                    } header: {
                        Text("About")
                            .foregroundColor(.colorWarning)
                    }
                    
                    Section {
                        HStack {
                            Text("Version")
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .foregroundColor(.colorEnergy)
                        }
                    } header: {
                        Text("App Info")
                            .foregroundColor(.colorWarning)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func rateApp() {
        SKStoreReviewController.requestReview()
    }
    
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/7c86d4be-1e56-4d97-a594-e457c6de7e45") {
            UIApplication.shared.open(url)
        }
    }
    
    private func openTerms() {
        if let url = URL(string: "https://www.termsfeed.com/live/c2061353-deef-46dd-acfc-70c0f1cb1185") {
            UIApplication.shared.open(url)
        }
    }
    
    private func getAppID() -> String {
        // Замените на реальный App ID из App Store Connect
        return "YOUR_APP_ID"
    }
}

