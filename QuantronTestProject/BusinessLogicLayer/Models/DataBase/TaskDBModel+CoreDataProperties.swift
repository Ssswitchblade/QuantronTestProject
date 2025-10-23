//
//  TaskDBModel+CoreDataProperties.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 20.10.2025.
//
//

public import Foundation
public import CoreData


public typealias TaskDBModelCoreDataPropertiesSet = NSSet

extension TaskDBModel {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskDBModel> {
        return NSFetchRequest<TaskDBModel>(entityName: "TaskDBModel")
    }

    @NSManaged public var id: String
    @NSManaged public var name: String
    @NSManaged public var completed: Bool
    @NSManaged public var photoBase64: String?
    @NSManaged public var date: String
    @NSManaged public var isLocallyDeleted: Bool
    @NSManaged public var isSynced: Bool
    @NSManaged public var apiID: String?
}

extension TaskDBModel : Identifiable {

}
