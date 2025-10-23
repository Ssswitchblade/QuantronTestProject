//
//  TasksManager.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 20.10.2025.
//  Updated by Kiro on 23.10.2025.
//

import Combine
import Foundation

protocol TasksManagerProtocol {
    func getTaskList(completion: @escaping (Result<[TaskModel], Error>) -> Void)
    func addTask(_ task: TaskModel, completion: @escaping (Result<Void, Error>) -> Void)
    func updateTask(_ task: TaskModel, completion: @escaping (Result<Void, Error>) -> Void)
    func deleteTask(id: String, completion: @escaping (Result<Void, Error>) -> Void)
    func getTask(id: String, completion: @escaping (Result<TaskModel, Error>) -> Void)
    var tasksDidChangeObservable: AnyPublisher<Void, Never> { get }
    var syncStateObservable: AnyPublisher<SyncState, Never> { get }
}

final class TasksManager: TasksManagerProtocol {

    private let tasksDBService: TasksDBServiceProtocol
    private let syncManager: TasksSyncManagerProtocol

    var tasksDidChangeObservable: AnyPublisher<Void, Never> {
        tasksDBService.tasksDidChange.eraseToAnyPublisher()
    }
    
    var syncStateObservable: AnyPublisher<SyncState, Never> {
        syncManager.statePublisher
    }

    init(
        tasksDBService: TasksDBServiceProtocol,
        syncManager: TasksSyncManagerProtocol
    ) {
        self.tasksDBService = tasksDBService
        self.syncManager = syncManager
    }

    func getTaskList(completion: @escaping (Result<[TaskModel], Error>) -> Void) {
        tasksDBService.fetchTasks { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let tasks):
                let filteredModels = tasks.filter { !$0.isLocallyDeleted }
                completion(.success(filteredModels))

                self.syncManager.requestSync()
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func addTask(_ task: TaskModel, completion: @escaping (Result<Void, Error>) -> Void) {
        tasksDBService.saveTask(task, isSynced: false, apiID: nil) { [weak self] result in
            switch result {
            case .success():
                completion(.success(()))

                self?.syncManager.requestSync()
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func updateTask(_ task: TaskModel, completion: @escaping (Result<Void, Error>) -> Void) {
        let isSynced = false
        tasksDBService.saveTask(task, isSynced: isSynced, apiID: task.apiID) { [weak self] result in
            switch result {
            case .success():
                completion(.success(()))

                self?.syncManager.requestSync()
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func deleteTask(id: String, completion: @escaping (Result<Void, Error>) -> Void) {
        tasksDBService.getTask(id: id) { [weak self] result in
            guard let self else { return }
            
            switch result {
            case .success(let task):
                let deletedTask = TaskModel(
                    id: task.id,
                    name: task.name,
                    completed: task.completed,
                    photoBase64: task.photoBase64,
                    date: task.date,
                    isLocallyDeleted: true,
                    apiID: task.apiID,
                    isSynced: false
                )
                
                self.tasksDBService.saveTask(deletedTask, isSynced: false, apiID: task.apiID) { saveResult in
                    switch saveResult {
                    case .success():
                        completion(.success(()))
  
                        self.syncManager.requestSync()
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func getTask(id: String, completion: @escaping (Result<TaskModel, Error>) -> Void) {
        tasksDBService.getTask(id: id, completion: completion)
    }
}
