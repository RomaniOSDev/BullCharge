//
//  GoalDetailView.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI

struct GoalDetailView: View {
    let goal: Goal
    @State private var dailyCharges: [DailyCharge] = []
    @State private var showResetAlert = false
    @State private var showDeleteAlert = false
    @Environment(\.dismiss) var dismiss
    
    private let dataService: DataServiceProtocol = CoreDataService()
    
    var body: some View {
        ZStack {
            Color.colorPit
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Заголовок
                    VStack(spacing: 8) {
                        Text(goal.title)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("\(Int(goal.progress * 100))% Complete")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.colorEnergy)
                    }
                    .padding()
                    
                    // График прогресса
                    ProgressChartView(goal: goal, dailyCharges: dailyCharges)
                        .frame(height: 200)
                        .padding()
                    
                    // Календарь отметок
                    CalendarMarkerView(goal: goal, dailyCharges: dailyCharges)
                        .padding()
                    
                    // Кнопка сброса
                    Button(action: {
                        showResetAlert = true
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Reset Goal")
                        }
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.colorDanger)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    
                    // Кнопка удаления
                    Button(action: {
                        showDeleteAlert = true
                    }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete Goal")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.colorDanger)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.colorDanger.opacity(0.2))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Goal Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadDailyCharges()
        }
        .alert("Reset Goal", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetGoal()
            }
        } message: {
            Text("This will reset the progress to zero. Are you sure?")
        }
        .alert("Delete Goal", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteGoal()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }
    
    private func loadDailyCharges() {
        dailyCharges = dataService.fetchDailyCharges(for: goal.id)
    }
    
    private func resetGoal() {
        // Создаём обновлённую цель с нулевым зарядом
        let updatedGoal = Goal(
            id: goal.id,
            title: goal.title,
            targetAmount: goal.targetAmount,
            currentCharge: 0,
            chargePerDay: goal.chargePerDay,
            deadline: goal.deadline,
            isCompleted: false,
            createdAt: goal.createdAt
        )
        _ = dataService.updateGoal(updatedGoal)
        dismiss()
    }
    
    private func deleteGoal() {
        _ = dataService.deleteGoal(by: goal.id)
        dismiss()
    }
}

// MARK: - Progress Chart

struct ProgressChartView: View {
    let goal: Goal
    let dailyCharges: [DailyCharge]
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            ZStack(alignment: .bottomLeading) {
                // Фон
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.colorDanger.opacity(0.2))
                
                // Линия прогресса
                Path { path in
                    let points = calculatePoints(width: width, height: height)
                    guard !points.isEmpty else { return }
                    
                    path.move(to: points[0])
                    for point in points.dropFirst() {
                        path.addLine(to: point)
                    }
                }
                .stroke(Color.colorEnergy, lineWidth: 3)
                
                // Заполнение под линией
                Path { path in
                    let points = calculatePoints(width: width, height: height)
                    guard !points.isEmpty else { return }
                    
                    path.move(to: CGPoint(x: 0, y: height))
                    path.addLines(points)
                    path.addLine(to: CGPoint(x: width, y: height))
                    path.closeSubpath()
                }
                .fill(Color.colorEnergy.opacity(0.3))
            }
        }
    }
    
    private func calculatePoints(width: CGFloat, height: CGFloat) -> [CGPoint] {
        let sortedCharges = dailyCharges.sorted { $0.date < $1.date }
        guard !sortedCharges.isEmpty else {
            return [CGPoint(x: 0, y: height), CGPoint(x: width, y: height)]
        }
        
        var points: [CGPoint] = []
        var cumulativeCharge: Double = 0
        
        let maxX = width
        let stepX = maxX / CGFloat(max(sortedCharges.count, 1))
        
        for (index, charge) in sortedCharges.enumerated() {
            if charge.isCompleted {
                cumulativeCharge += goal.chargePerDay
            }
            
            let x = CGFloat(index) * stepX
            let progress = min(cumulativeCharge / goal.targetAmount, 1.0)
            let y = height * (1 - CGFloat(progress))
            
            points.append(CGPoint(x: x, y: y))
        }
        
        return points
    }
}

// MARK: - Calendar Marker

struct CalendarMarkerView: View {
    let goal: Goal
    let dailyCharges: [DailyCharge]
    
    private let calendar = Calendar.current
    private let daysInWeek = 7
    private let weeksToShow = 4
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Calendar")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: daysInWeek), spacing: 8) {
                // Заголовки дней недели
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.colorWarning)
                        .frame(maxWidth: .infinity)
                }
                
                // Дни календаря
                ForEach(calendarDays, id: \.self) { date in
                    DayMarkerView(date: date, charge: chargeForDate(date))
                }
            }
        }
    }
    
    private var calendarDays: [Date] {
        var days: [Date] = []
        let startDate = calendar.startOfDay(for: Date())
        
        for week in 0..<weeksToShow {
            for day in 0..<daysInWeek {
                if let date = calendar.date(byAdding: .day, value: week * 7 + day - (weeksToShow * 7 / 2), to: startDate) {
                    days.append(date)
                }
            }
        }
        
        return days
    }
    
    private func chargeForDate(_ date: Date) -> DailyCharge? {
        let normalizedDate = calendar.startOfDay(for: date)
        return dailyCharges.first { calendar.isDate($0.date, inSameDayAs: normalizedDate) }
    }
}

struct DayMarkerView: View {
    let date: Date
    let charge: DailyCharge?
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        ZStack {
            if isToday {
                Circle()
                    .stroke(Color.colorWarning, lineWidth: 2)
            }
            
            if let charge = charge {
                if charge.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.colorEnergy)
                } else {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.colorDanger)
                }
            } else {
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .frame(width: 32, height: 32)
    }
}

