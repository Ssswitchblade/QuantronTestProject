//
//  TasksDBService.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 20.10.2025.
//

import Foundation
import CoreData
import Combine

protocol TasksDBServiceProtocol {
    func fetchTasks(completion: @escaping (Result<[TaskModel], Error>) -> Void)
    func saveTask(_ task: TaskModel, isSynced: Bool, apiID: String?, completion: ((Result<Void, Error>) -> Void)?)
    func getTask(id: String, completion: @escaping (Result<TaskModel, Error>) -> Void)
    func deleteTask(_ taskID: String, completion: ((Result<Void, Error>) -> Void)?)
    func getAsyncTaskList(completion: @escaping (Result<[TaskDBModel], Error>) -> Void)
    func saveTaskList(_ taskModels: [TaskItemCodable],  completion: @escaping ((Result<Void, Error>) -> Void))
    
    var tasksDidChange: AnyPublisher<Void, Never> { get }
}

final class TasksDBService: TasksDBServiceProtocol {

    private let dataWorker: CoreDataWorker

    // Combine publisher to notify about any task changes
    private let tasksDidChangeSubject = PassthroughSubject<Void, Never>()
    var tasksDidChange: AnyPublisher<Void, Never> {
        tasksDidChangeSubject.eraseToAnyPublisher()
    }

    init(dataWorker: CoreDataWorker) {
        self.dataWorker = dataWorker
    }

    func fetchTasks(completion: @escaping (Result<[TaskModel], Error>) -> Void) {
        dataWorker.fetchObjectIDs(ofType: TaskDBModel.self) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let ids):
                let tasksDBModels: [TaskDBModel] = self.dataWorker.objectsInViewContext(with: ids)

                completion(.success(
                    tasksDBModels
                    .map { TaskModel(dbModel: $0)})
                )
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func saveTask(_ task: TaskModel, isSynced: Bool, apiID: String?,  completion: ((Result<Void, Error>) -> Void)? = nil) {
        let predicate = NSPredicate(format: "id == %@", task.id as CVarArg)
        dataWorker.saveObject(
            ofType: TaskDBModel.self,
            matching: predicate,
            configure: { (taskDB: TaskDBModel, context) in
                taskDB.name = task.name
                taskDB.completed = task.completed
                taskDB.photoBase64 = task.photoBase64
                taskDB.isSynced = isSynced
                taskDB.apiID = apiID
                taskDB.isLocallyDeleted = task.isLocallyDeleted
            },
            create: { context -> TaskDBModel in
                let newDBModel = TaskDBModel(context: context)
                newDBModel.id = task.id
                newDBModel.name = task.name
                newDBModel.completed = task.completed
                newDBModel.date = task.date
                newDBModel.photoBase64 = task.photoBase64
                newDBModel.isLocallyDeleted = task.isLocallyDeleted
                newDBModel.isSynced = isSynced
                newDBModel.apiID = apiID
                return newDBModel
            }
        ) { [weak self] result in
            switch result {
            case .success(_):
                completion?(.success(()))
                self?.tasksDidChangeSubject.send(())
            case .failure(let error):
                completion?(.failure(error))
            }
        }
    }

    func saveTaskList(_ taskModels: [TaskItemCodable],  completion: @escaping ((Result<Void, Error>) -> Void)) {
        guard !taskModels.isEmpty else {
            completion(.success(()))
            return
        }
        
        // Convert TaskItemCodable to dictionary format for batch insert
        let objects: [[String: Any]] = taskModels.map { taskModel in
            return [
                "id": UUID().uuidString, // Local unique ID
                "name": taskModel.name,
                "completed": taskModel.completed,
                "photoBase64": taskModel.photoBase64 ?? "",
                "date": taskModel.date,
                "isLocallyDeleted": false,
                "isSynced": true,
                "apiID": taskModel.id
            ]
        }

        dataWorker.batchInsert(
            entityName: "TaskDBModel",
            objects: objects
        ) { [weak self] result in
            switch result {
            case .success:
                self?.tasksDidChangeSubject.send(())
                completion(.success(()))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func getTask(id: String, completion: @escaping (Result<TaskModel, Error>) -> Void) {
        let predicate = NSPredicate(format: "id == %@", id)
        dataWorker.fetchObjectIDs(ofType: TaskDBModel.self, predicate: predicate) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let ids):
                let tasksDBModels: [TaskDBModel] = self.dataWorker.objectsInViewContext(with: ids)
 
                guard let modelDB = tasksDBModels.first else { return }
                completion(.success(TaskModel(dbModel: modelDB)))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func deleteTask(_ taskID: String, completion: ((Result<Void, any Error>) -> Void)?) {
        let predicate = NSPredicate(format: "id == %@", taskID)
        dataWorker.deleteObjects(ofType: TaskDBModel.self, matching: predicate) { [weak self] result in
            switch result {
            case .success(_):
                completion?(.success(()))
                self?.tasksDidChangeSubject.send(())
            case .failure(let error):
                completion?(.failure(error))
            }
        }

    }

    func getAsyncTaskList(completion: @escaping (Result<[TaskDBModel], Error>) -> Void) {
        dataWorker.fetchAllAsync(of: TaskDBModel.self) { result in
            switch result {
            case .success(let dbModels):
                completion(.success(dbModels))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

}
