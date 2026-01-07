//
//  GoalEntity+CoreDataProperties.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import CoreData

extension GoalEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<GoalEntity> {
        return NSFetchRequest<GoalEntity>(entityName: "GoalEntity")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var targetAmount: Double
    @NSManaged public var currentCharge: Double
    @NSManaged public var chargePerDay: Double
    @NSManaged public var deadline: Date?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var dailyCharges: NSSet?
}

extension GoalEntity {
    @objc(addDailyChargesObject:)
    @NSManaged public func addToDailyCharges(_ value: DailyChargeEntity)
    
    @objc(removeDailyChargesObject:)
    @NSManaged public func removeFromDailyCharges(_ value: DailyChargeEntity)
    
    @objc(addDailyCharges:)
    @NSManaged public func addToDailyCharges(_ values: NSSet)
    
    @objc(removeDailyCharges:)
    @NSManaged public func removeFromDailyCharges(_ values: NSSet)
}

