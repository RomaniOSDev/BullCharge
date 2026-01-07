//
//  CoreDataStack.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import CoreData
import Foundation

class CoreDataStack {
    static let shared = CoreDataStack()
    
    private var _persistentContainer: NSPersistentContainer?
    private let loadSemaphore = DispatchSemaphore(value: 0)
    private var loadError: Error?
    
    var persistentContainer: NSPersistentContainer {
        if let container = _persistentContainer {
            return container
        }
        
        // Пытаемся загрузить модель из файла
        var container: NSPersistentContainer
        if let modelURL = Bundle.main.url(forResource: "BullChargeModel", withExtension: "momd") {
            guard let model = NSManagedObjectModel(contentsOf: modelURL) else {
                print("⚠️ Failed to load model from file, creating programmatically...")
                container = createPersistentContainerWithProgrammaticModel()
                _persistentContainer = container
                return container
            }
            container = NSPersistentContainer(name: "BullChargeModel", managedObjectModel: model)
        } else {
            print("⚠️ Model file not found, creating programmatically...")
            container = createPersistentContainerWithProgrammaticModel()
            _persistentContainer = container
            return container
        }
        
        var loadError: Error?
        let semaphore = DispatchSemaphore(value: 0)
        
        container.loadPersistentStores { description, error in
            if let error = error {
                print("❌ CoreData failed to load: \(error.localizedDescription)")
                if let nsError = error as NSError? {
                    print("   Error domain: \(nsError.domain)")
                    print("   Error code: \(nsError.code)")
                    print("   Error info: \(nsError.userInfo)")
                    if let underlyingError = nsError.userInfo[NSUnderlyingErrorKey] as? NSError {
                        print("   Underlying error: \(underlyingError.localizedDescription)")
                    }
                }
                loadError = error
            } else {
                print("✅ CoreData model loaded successfully")
                print("   Store URL: \(description.url?.absoluteString ?? "unknown")")
                // Проверяем, что сущности доступны
                let entities = container.managedObjectModel.entities
                print("   Available entities: \(entities.map { $0.name ?? "unnamed" })")
            }
            semaphore.signal()
        }
        
        // Ждем завершения загрузки (с таймаутом 5 секунд)
        let result = semaphore.wait(timeout: .now() + 5.0)
        if result == .timedOut {
            print("⚠️ CoreData load timeout - stores may not be loaded yet")
        }
        
        if let error = loadError {
            fatalError("CoreData failed to load: \(error.localizedDescription)")
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        _persistentContainer = container
        return container
    }
    
    private func createPersistentContainerWithProgrammaticModel() -> NSPersistentContainer {
        print("🔧 Creating CoreData model programmatically...")
        
        let model = NSManagedObjectModel()
        
        // GoalEntity
        let goalEntity = NSEntityDescription()
        goalEntity.name = "GoalEntity"
        goalEntity.managedObjectClassName = "GoalEntity"
        
        let goalId = NSAttributeDescription()
        goalId.name = "id"
        goalId.attributeType = .UUIDAttributeType
        goalId.isOptional = false
        
        let goalTitle = NSAttributeDescription()
        goalTitle.name = "title"
        goalTitle.attributeType = .stringAttributeType
        goalTitle.isOptional = false
        
        let goalTargetAmount = NSAttributeDescription()
        goalTargetAmount.name = "targetAmount"
        goalTargetAmount.attributeType = .doubleAttributeType
        goalTargetAmount.isOptional = false
        goalTargetAmount.defaultValue = 0.0
        
        let goalCurrentCharge = NSAttributeDescription()
        goalCurrentCharge.name = "currentCharge"
        goalCurrentCharge.attributeType = .doubleAttributeType
        goalCurrentCharge.isOptional = false
        goalCurrentCharge.defaultValue = 0.0
        
        let goalChargePerDay = NSAttributeDescription()
        goalChargePerDay.name = "chargePerDay"
        goalChargePerDay.attributeType = .doubleAttributeType
        goalChargePerDay.isOptional = false
        goalChargePerDay.defaultValue = 0.0
        
        let goalDeadline = NSAttributeDescription()
        goalDeadline.name = "deadline"
        goalDeadline.attributeType = .dateAttributeType
        goalDeadline.isOptional = true
        
        let goalIsCompleted = NSAttributeDescription()
        goalIsCompleted.name = "isCompleted"
        goalIsCompleted.attributeType = .booleanAttributeType
        goalIsCompleted.isOptional = false
        goalIsCompleted.defaultValue = false
        
        let goalCreatedAt = NSAttributeDescription()
        goalCreatedAt.name = "createdAt"
        goalCreatedAt.attributeType = .dateAttributeType
        goalCreatedAt.isOptional = false
        
        goalEntity.properties = [goalId, goalTitle, goalTargetAmount, goalCurrentCharge, goalChargePerDay, goalDeadline, goalIsCompleted, goalCreatedAt]
        
        // DailyChargeEntity
        let chargeEntity = NSEntityDescription()
        chargeEntity.name = "DailyChargeEntity"
        chargeEntity.managedObjectClassName = "DailyChargeEntity"
        
        let chargeId = NSAttributeDescription()
        chargeId.name = "id"
        chargeId.attributeType = .UUIDAttributeType
        chargeId.isOptional = false
        
        let chargeDate = NSAttributeDescription()
        chargeDate.name = "date"
        chargeDate.attributeType = .dateAttributeType
        chargeDate.isOptional = false
        
        let chargeIsCompleted = NSAttributeDescription()
        chargeIsCompleted.name = "isCompleted"
        chargeIsCompleted.attributeType = .booleanAttributeType
        chargeIsCompleted.isOptional = false
        chargeIsCompleted.defaultValue = false
        
        chargeEntity.properties = [chargeId, chargeDate, chargeIsCompleted]
        
        // Relationship: GoalEntity -> DailyChargeEntity
        let goalToCharges = NSRelationshipDescription()
        goalToCharges.name = "dailyCharges"
        goalToCharges.destinationEntity = chargeEntity
        goalToCharges.maxCount = 0 // to many
        goalToCharges.deleteRule = .cascadeDeleteRule
        
        // Relationship: DailyChargeEntity -> GoalEntity
        let chargeToGoal = NSRelationshipDescription()
        chargeToGoal.name = "goal"
        chargeToGoal.destinationEntity = goalEntity
        chargeToGoal.maxCount = 1 // to one
        chargeToGoal.deleteRule = .nullifyDeleteRule
        
        // Устанавливаем инверсные отношения
        goalToCharges.inverseRelationship = chargeToGoal
        chargeToGoal.inverseRelationship = goalToCharges
        
        goalEntity.properties.append(goalToCharges)
        chargeEntity.properties.append(chargeToGoal)
        
        model.entities = [goalEntity, chargeEntity]
        
        let container = NSPersistentContainer(name: "BullChargeModel", managedObjectModel: model)
        
        var loadError: Error?
        let semaphore = DispatchSemaphore(value: 0)
        
        container.loadPersistentStores { description, error in
            if let error = error {
                print("❌ Failed to load programmatic model: \(error.localizedDescription)")
                loadError = error
            } else {
                print("✅ Programmatic CoreData model loaded successfully")
                print("   Store URL: \(description.url?.absoluteString ?? "unknown")")
            }
            semaphore.signal()
        }
        
        let result = semaphore.wait(timeout: .now() + 5.0)
        if result == .timedOut {
            print("⚠️ Programmatic model load timeout")
        }
        
        if let error = loadError {
            fatalError("Failed to load programmatic CoreData model: \(error.localizedDescription)")
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }
    
    var viewContext: NSManagedObjectContext {
        let container = persistentContainer
        let context = container.viewContext
        
        // Проверяем, что контекст имеет persistentStoreCoordinator
        if context.persistentStoreCoordinator == nil {
            print("⚠️ Context has no persistentStoreCoordinator, forcing container load")
            _ = persistentContainer // Принудительно загружаем контейнер
        }
        
        return context
    }
    
    func save() {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Failed to save context: \(error.localizedDescription)")
            }
        }
    }
    
    func saveAsync() {
        let context = persistentContainer.newBackgroundContext()
        context.perform {
            if context.hasChanges {
                do {
                    try context.save()
                } catch {
                    print("Failed to save context: \(error.localizedDescription)")
                }
            }
        }
    }
}

