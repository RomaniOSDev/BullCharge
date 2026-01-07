//
//  DataService.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import CoreData

protocol DataServiceProtocol {
    func fetchAllGoals() -> [Goal]
    func fetchActiveGoals() -> [Goal]
    func fetchCompletedGoals() -> [Goal]
    func fetchGoal(by id: UUID) -> Goal?
    func createGoal(_ goal: Goal) -> Bool
    func updateGoal(_ goal: Goal) -> Bool
    func deleteGoal(by id: UUID) -> Bool
    func markDailyCharge(goalId: UUID, date: Date, isCompleted: Bool) -> Bool
    func fetchDailyCharges(for goalId: UUID) -> [DailyCharge]
    func fetchDailyCharge(goalId: UUID, date: Date) -> DailyCharge?
}

class CoreDataService: DataServiceProtocol {
    private var context: NSManagedObjectContext {
        // Всегда получаем свежий контекст из загруженного контейнера
        return CoreDataStack.shared.viewContext
    }
    
    init() {
        // Убеждаемся, что CoreData загружен
        _ = CoreDataStack.shared.persistentContainer
    }
    
    // MARK: - Goals
    
    func fetchAllGoals() -> [Goal] {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \GoalEntity.createdAt, ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { $0.toModel() }
        } catch {
            print("Failed to fetch goals: \(error)")
            return []
        }
    }
    
    func fetchActiveGoals() -> [Goal] {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == NO")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \GoalEntity.createdAt, ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { $0.toModel() }
        } catch {
            print("Failed to fetch active goals: \(error)")
            return []
        }
    }
    
    func fetchCompletedGoals() -> [Goal] {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == YES")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \GoalEntity.createdAt, ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { $0.toModel() }
        } catch {
            print("Failed to fetch completed goals: \(error)")
            return []
        }
    }
    
    func fetchGoal(by id: UUID) -> Goal? {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        
        do {
            let entity = try context.fetch(request).first
            return entity?.toModel()
        } catch {
            print("Failed to fetch goal: \(error)")
            return nil
        }
    }
    
    func createGoal(_ goal: Goal) -> Bool {
        // Проверяем, что контекст валиден
        if context.persistentStoreCoordinator == nil {
            print("❌ CoreData context is not properly initialized")
            print("   Attempting to reinitialize CoreData stack...")
            // Пытаемся переинициализировать
            let newContext = CoreDataStack.shared.viewContext
            if newContext.persistentStoreCoordinator == nil {
                print("   ❌ Failed to reinitialize context")
                return false
            }
            print("   ✅ Context reinitialized, but we need to use new context")
            // Используем новый контекст для создания
            return createGoalWithContext(goal, context: newContext)
        }
        
        return createGoalWithContext(goal, context: context)
    }
    
    private func createGoalWithContext(_ goal: Goal, context: NSManagedObjectContext) -> Bool {
        // Проверяем, что контекст имеет coordinator
        guard let coordinator = context.persistentStoreCoordinator else {
            print("❌ Context has no persistentStoreCoordinator")
            return false
        }
        
        // Используем NSEntityDescription для безопасного создания
        guard let entityDescription = NSEntityDescription.entity(forEntityName: "GoalEntity", in: context) else {
            print("❌ Failed to find GoalEntity description in CoreData model")
            let availableEntities = coordinator.managedObjectModel.entities.map { $0.name ?? "unnamed" }
            print("   Available entities: \(availableEntities)")
            return false
        }
        
        let entity = GoalEntity(entity: entityDescription, insertInto: context)
        entity.id = goal.id
        entity.title = goal.title
        entity.targetAmount = goal.targetAmount
        entity.currentCharge = goal.currentCharge
        entity.chargePerDay = goal.chargePerDay
        entity.deadline = goal.deadline
        entity.isCompleted = goal.isCompleted
        entity.createdAt = goal.createdAt
        
        do {
            try context.save()
            print("✅ Goal created successfully: \(goal.title)")
            return true
        } catch {
            print("❌ Failed to create goal: \(error.localizedDescription)")
            if let nsError = error as NSError? {
                print("   Error domain: \(nsError.domain)")
                print("   Error code: \(nsError.code)")
                print("   Error info: \(nsError.userInfo)")
            }
            context.rollback()
            return false
        }
    }
    
    func updateGoal(_ goal: Goal) -> Bool {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", goal.id as CVarArg)
        request.fetchLimit = 1
        
        do {
            guard let entity = try context.fetch(request).first else {
                return false
            }
            
            entity.title = goal.title
            entity.targetAmount = goal.targetAmount
            entity.currentCharge = goal.currentCharge
            entity.chargePerDay = goal.chargePerDay
            entity.deadline = goal.deadline
            entity.isCompleted = goal.isCompleted
            
            try context.save()
            return true
        } catch {
            print("Failed to update goal: \(error)")
            context.rollback()
            return false
        }
    }
    
    func deleteGoal(by id: UUID) -> Bool {
        let request: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        
        do {
            guard let entity = try context.fetch(request).first else {
                return false
            }
            
            context.delete(entity)
            try context.save()
            return true
        } catch {
            print("Failed to delete goal: \(error)")
            context.rollback()
            return false
        }
    }
    
    // MARK: - Daily Charges
    
    func markDailyCharge(goalId: UUID, date: Date, isCompleted: Bool) -> Bool {
        // Находим цель
        let goalRequest: NSFetchRequest<GoalEntity> = GoalEntity.fetchRequest()
        goalRequest.predicate = NSPredicate(format: "id == %@", goalId as CVarArg)
        goalRequest.fetchLimit = 1
        
        do {
            guard let goalEntity = try context.fetch(goalRequest).first else {
                return false
            }
            
            // Нормализуем дату (убираем время)
            let calendar = Calendar.current
            let normalizedDate = calendar.startOfDay(for: date)
            
            // Ищем существующую запись
            let chargeRequest: NSFetchRequest<DailyChargeEntity> = DailyChargeEntity.fetchRequest()
            chargeRequest.predicate = NSPredicate(format: "goal.id == %@ AND date >= %@ AND date < %@",
                                                  goalId as CVarArg,
                                                  normalizedDate as CVarArg,
                                                  calendar.date(byAdding: .day, value: 1, to: normalizedDate)! as CVarArg)
            chargeRequest.fetchLimit = 1
            
            let existingCharge = try context.fetch(chargeRequest).first
            
            if let charge = existingCharge {
                // Обновляем существующую
                charge.isCompleted = isCompleted
            } else {
                // Создаём новую
                guard let chargeDescription = NSEntityDescription.entity(forEntityName: "DailyChargeEntity", in: context) else {
                    print("❌ Failed to find DailyChargeEntity description in CoreData model")
                    return false
                }
                let charge = DailyChargeEntity(entity: chargeDescription, insertInto: context)
                charge.id = UUID()
                charge.date = normalizedDate
                charge.isCompleted = isCompleted
                charge.goal = goalEntity
            }
            
            // Обновляем заряд цели
            // Проверяем, был ли день уже отмечен ранее
            let wasCompleted = existingCharge?.isCompleted ?? false
            
            if isCompleted && !wasCompleted {
                // Добавляем заряд только если день не был отмечен ранее
                let oldCharge = goalEntity.currentCharge
                goalEntity.currentCharge = min(goalEntity.currentCharge + goalEntity.chargePerDay, goalEntity.targetAmount)
                print("✅ Added charge: \(oldCharge) + \(goalEntity.chargePerDay) = \(goalEntity.currentCharge) / \(goalEntity.targetAmount)")
            } else if !isCompleted && wasCompleted {
                // Медвежья атака: если день был выполнен, а теперь нет - уменьшаем заряд
                let oldCharge = goalEntity.currentCharge
                goalEntity.currentCharge = max(0, goalEntity.currentCharge - goalEntity.chargePerDay * 2)
                print("❌ Bear attack: \(oldCharge) - \(goalEntity.chargePerDay * 2) = \(goalEntity.currentCharge) / \(goalEntity.targetAmount)")
            } else {
                print("ℹ️ No change: wasCompleted=\(wasCompleted), isCompleted=\(isCompleted)")
            }
            // Если статус не изменился, ничего не делаем
            
            // Проверяем завершение цели
            if goalEntity.currentCharge >= goalEntity.targetAmount {
                goalEntity.isCompleted = true
            }
            
            try context.save()
            return true
        } catch {
            print("Failed to mark daily charge: \(error)")
            context.rollback()
            return false
        }
    }
    
    func fetchDailyCharges(for goalId: UUID) -> [DailyCharge] {
        let request: NSFetchRequest<DailyChargeEntity> = DailyChargeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "goal.id == %@", goalId as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DailyChargeEntity.date, ascending: true)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { $0.toModel(goalId: goalId) }
        } catch {
            print("Failed to fetch daily charges: \(error)")
            return []
        }
    }
    
    func fetchDailyCharge(goalId: UUID, date: Date) -> DailyCharge? {
        let calendar = Calendar.current
        let normalizedDate = calendar.startOfDay(for: date)
        
        let request: NSFetchRequest<DailyChargeEntity> = DailyChargeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "goal.id == %@ AND date >= %@ AND date < %@",
                                       goalId as CVarArg,
                                       normalizedDate as CVarArg,
                                       calendar.date(byAdding: .day, value: 1, to: normalizedDate)! as CVarArg)
        request.fetchLimit = 1
        
        do {
            let entity = try context.fetch(request).first
            return entity?.toModel(goalId: goalId)
        } catch {
            print("Failed to fetch daily charge: \(error)")
            return nil
        }
    }
}

// MARK: - Extensions

extension GoalEntity {
    func toModel() -> Goal {
        return Goal(
            id: id,
            title: title,
            targetAmount: targetAmount,
            currentCharge: currentCharge,
            chargePerDay: chargePerDay,
            deadline: deadline,
            isCompleted: isCompleted,
            createdAt: createdAt
        )
    }
}

extension DailyChargeEntity {
    func toModel(goalId: UUID) -> DailyCharge {
        return DailyCharge(
            id: id,
            date: date,
            goalId: goalId,
            isCompleted: isCompleted
        )
    }
}

