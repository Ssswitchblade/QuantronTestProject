//
//  CoreDataStack.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 20.10.2025.
//

import CoreData

final class CoreDataStack {
    static let shared = CoreDataStack(modelName: "CoreDataModel")

    let container: NSPersistentContainer
    private(set) var isStoreLoaded = false
    private(set) var loadError: Error?

    private init(modelName: String) {
        container = NSPersistentContainer(name: modelName)
        container.loadPersistentStores { [weak self] storeDescription, error in
            if let error = error {
                print("⚠️ CoreData store failed to load: \(error)")
                self?.loadError = error
                self?.isStoreLoaded = false
            } else {
                self?.isStoreLoaded = true
                print("✅ CoreData store loaded successfully")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func newBackgroundContext() -> NSManagedObjectContext {
        let ctx = container.newBackgroundContext()
        ctx.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return ctx
    }
}
