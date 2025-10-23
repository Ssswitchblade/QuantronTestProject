//
//  CoreDataWorker.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 20.10.2025.
//

import Foundation
import CoreData

final class CoreDataWorker {
    private let container: NSPersistentContainer

    init(container: NSPersistentContainer = CoreDataStack.shared.container) {
        self.container = container
    }

    func saveObject<T: NSManagedObject>(
        ofType type: T.Type = T.self,
        matching predicate: NSPredicate? = nil,
        configure: @escaping (T, NSManagedObjectContext) -> Void,
        create: @escaping (NSManagedObjectContext) -> T,
        completion: ((Result<NSManagedObjectID, Error>) -> Void)? = nil
    ) {
        container.performBackgroundTask { context in
            context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            do {
                let object: T
                if let predicate = predicate {
                    let request = NSFetchRequest<T>(entityName: String(describing: T.self))
                    request.predicate = predicate
                    request.fetchLimit = 1
                    if let existing = try context.fetch(request).first {
                        object = existing
                    } else {
                        object = create(context)
                    }
                } else {
                    object = create(context)
                }

                configure(object, context)

                if context.hasChanges {
                    try context.save()
                }

                let objectID = object.objectID
                DispatchQueue.main.async { completion?(.success(objectID)) }
            } catch {
                context.rollback()
                DispatchQueue.main.async { completion?(.failure(error)) }
            }
        }
    }

    func deleteObjects<T: NSManagedObject>(
        ofType type: T.Type = T.self,
        matching predicate: NSPredicate,
        completion: ((Result<[NSManagedObjectID], Error>) -> Void)? = nil
    ) {
        container.performBackgroundTask { context in
            do {
                let request = NSFetchRequest<T>(entityName: String(describing: T.self))
                request.predicate = predicate

                let results = try context.fetch(request)
                let objectIDs = results.map { $0.objectID }

                for obj in results {
                    context.delete(obj)
                }

                if context.hasChanges {
                    try context.save()
                }

                DispatchQueue.main.async { completion?(.success(objectIDs)) }
            } catch {
                context.rollback()
                DispatchQueue.main.async { completion?(.failure(error)) }
            }
        }
    }
    
    func fetchObjectIDs<T: NSManagedObject>(
        ofType type: T.Type = T.self,
        predicate: NSPredicate? = nil,
        sortDescriptors: [NSSortDescriptor]? = nil,
        fetchLimit: Int? = nil,
        completion: ((Result<[NSManagedObjectID], Error>) -> Void)? = nil
    ) {
        container.performBackgroundTask { context in
            do {
                let request = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: T.self))
                request.resultType = .managedObjectIDResultType
                request.predicate = predicate
                request.sortDescriptors = sortDescriptors
                if let limit = fetchLimit { request.fetchLimit = limit }

                let results = try context.fetch(request)
                let ids = results.compactMap { $0 as? NSManagedObjectID }
                DispatchQueue.main.async { completion?(.success(ids)) }
            } catch {
                DispatchQueue.main.async { completion?(.failure(error)) }
            }
        }
    }

    func objectsInViewContext<T: NSManagedObject>(
        with objectIDs: [NSManagedObjectID],
        as type: T.Type = T.self
    ) -> [T] {
        var results: [T] = []
        let viewContext = container.viewContext
        viewContext.performAndWait {
            for id in objectIDs {
                if let obj = try? viewContext.existingObject(with: id) as? T {
                    results.append(obj)
                }
            }
        }
        return results
    }

    func fetchAllAsync<T: NSManagedObject>(
           of type: T.Type,
           predicate: NSPredicate? = nil,
           sortDescriptors: [NSSortDescriptor]? = nil,
           completion: @escaping (Result<[T], Error>) -> Void
       ) {
           container.performBackgroundTask { context in
               do {
                   let request = T.fetchRequest()
                   guard let typedRequest = request as? NSFetchRequest<T> else {
                       throw NSError(domain: "CoreDataError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid fetch request type"])
                   }
                   typedRequest.predicate = predicate
                   typedRequest.sortDescriptors = sortDescriptors
                   
                   let result = try context.fetch(typedRequest)
                   completion(.success(result))
               } catch {
                       completion(.failure(error))
               }
           }
       }

    func batchInsert(
        entityName: String,
        objects: [[String: Any]],
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        guard !objects.isEmpty else {
            DispatchQueue.main.async { completion(.success(())) }
            return
        }
        
        container.performBackgroundTask { context in
            do {
                let batchInsert = NSBatchInsertRequest(
                    entityName: entityName,
                    objects: objects
                )
                
                batchInsert.resultType = .objectIDs
                
                let result = try context.execute(batchInsert) as? NSBatchInsertResult
                
                if let objectIDs = result?.result as? [NSManagedObjectID] {
                    let changes = [NSInsertedObjectsKey: objectIDs]
                    NSManagedObjectContext.mergeChanges(
                        fromRemoteContextSave: changes,
                        into: [self.container.viewContext]
                    )
                }
                
                DispatchQueue.main.async { completion(.success(())) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }
}
