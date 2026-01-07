//
//  DailyChargeEntity+CoreDataProperties.swift
//  BullCharge
//
//  Created by Роман Главацкий on 07.01.2026.
//

import Foundation
import CoreData

extension DailyChargeEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<DailyChargeEntity> {
        return NSFetchRequest<DailyChargeEntity>(entityName: "DailyChargeEntity")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var date: Date
    @NSManaged public var isCompleted: Bool
    @NSManaged public var goal: GoalEntity?
}

