//
//  AppCoordinator.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import SwiftUI
import Combine

class AppCoordinator: ObservableObject {
    @Published var path = NavigationPath()
    
    func navigate(to destination: AppDestination) {
        path.append(destination)
    }
    
    func pop() {
        path.removeLast()
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
}

enum AppDestination: Hashable {
    case goalList
    case goalDetail(UUID) // Используем ID вместо объекта
    case goalCreator
    case dailyCheckIn(UUID) // Используем ID вместо объекта
}

