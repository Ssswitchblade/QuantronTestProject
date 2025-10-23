//
//  TasksSyncManager.swift
//  QuantronTestProject
//
//  Created by Kiro on 23.10.2025.
//

import Foundation
import Combine

enum SyncState: Equatable {
    case idle
    case syncing(progress: SyncProgress)
    case error(SyncError)
    
    struct SyncProgress: Equatable {
        let totalOperations: Int
        let completedOperations: Int
    }
}

enum SyncError: Error, Equatable {
    case networkError(description: String, retryCount: Int)
    case serverError(statusCode: Int, message: String?)
    case dataError(description: String)
    case maxRetriesExceeded(lastError: String)
    
    static func == (lhs: SyncError, rhs: SyncError) -> Bool {
        switch (lhs, rhs) {
        case (.networkError(let lDesc, let lRetry), .networkError(let rDesc, let rRetry)):
            return lDesc == rDesc && lRetry == rRetry
        case (.serverError(let lCode, let lMsg), .serverError(let rCode, let rMsg)):
            return lCode == rCode && lMsg == rMsg
        case (.dataError(let lDesc), .dataError(let rDesc)):
            return lDesc == rDesc
        case (.maxRetriesExceeded(let lError), .maxRetriesExceeded(let rError)):
            return lError == rError
        default:
            return false
        }
    }
}

enum SyncOperation {
    case create(TaskModel)
    case update(TaskModel)
    case delete(taskID: String, apiID: String?)
    case fullSync
}


protocol TasksSyncManagerProtocol {
    var statePublisher: AnyPublisher<SyncState, Never> { get }
    func requestSync()
    func getCurrentState() -> SyncState
}

final class TasksSyncManager: TasksSyncManagerProtocol {

    private let syncQueue = DispatchQueue(label: "com.app.syncQueue", qos: .utility)
    
    private var isSyncing: Bool = false
    private var pendingSyncRequest: Bool = false
    private var currentState: SyncState = .idle
    
    private let localDB: TasksDBServiceProtocol
    private let remoteAPI: TasksAPIServiceProtocol
    private let networkMonitor: NetworkMonitorServiceProtocol
    
    private let stateSubject = CurrentValueSubject<SyncState, Never>(.idle)
    var statePublisher: AnyPublisher<SyncState, Never> {
        stateSubject.eraseToAnyPublisher()
    }
    
    private let maxRetries = 3
    private let baseRetryDelay: TimeInterval = 2.0
    
    private var cancellables = Set<AnyCancellable>()
    
    private var lastNetworkChangeTime: Date?
    private let networkDebounceInterval: TimeInterval = 1.0
    
    init(
        localDB: TasksDBServiceProtocol,
        remoteAPI: TasksAPIServiceProtocol,
        networkMonitor: NetworkMonitorServiceProtocol
    ) {
        self.localDB = localDB
        self.remoteAPI = remoteAPI
        self.networkMonitor = networkMonitor
        
        setupNetworkMonitoring()
    }
    
    private func setupNetworkMonitoring() {
        networkMonitor.connectionPublisher
            .debounce(for: .seconds(networkDebounceInterval), scheduler: DispatchQueue.main)
            .sink { [weak self] isConnected in
                guard let self = self else { return }
                
                if isConnected {
                    self.requestSync()
                }
            }
            .store(in: &cancellables)
    }

    
    func requestSync() {
        syncQueue.async { [weak self] in
            guard let self = self else { return }
            
            if self.isSyncing {
                self.pendingSyncRequest = true
                return
            }
            
            self.performSync()
        }
    }

    func getCurrentState() -> SyncState {
        return stateSubject.value
    }

    private func performSync() {
        toSyncing()

        performFullSync()
    }
    
    private func performFullSync() {
        
        let group = DispatchGroup()
        
        var localTasks: [TaskModel] = []
        var remoteTasks: [TaskItemCodable] = []
        var fetchError: SyncError?
        
        group.enter()
        localDB.fetchTasks { result in
            switch result {
            case .success(let tasks):
                localTasks = tasks
            case .failure(let error):
                fetchError = .dataError(description: "Failed to fetch local tasks: \(error.localizedDescription)")
            }
            group.leave()
        }

        group.enter()
        performWithRetry(operation: { [weak self] completion in
            self?.remoteAPI.getTaskList(completion: completion)
        }) { result in
            
            switch result {
            case .success(let tasks):
                remoteTasks = tasks
            case .failure(let error):
                fetchError = error
            }
            group.leave()
        }
        
        group.notify(queue: syncQueue) { [weak self] in
            guard let self = self else { return }
            
            if let error = fetchError {
                self.completeSyncOperation(success: false, error: error)
                return
            }
            
            self.reconcileTasks(localTasks: localTasks, remoteTasks: remoteTasks)
        }
    }
    
    private func reconcileTasks(localTasks: [TaskModel], remoteTasks: [TaskItemCodable]) {
        
        let group = DispatchGroup()
        var syncError: SyncError?
        

        let unsyncedTasks = localTasks.filter { !$0.isSynced }
        if !unsyncedTasks.isEmpty {
            group.enter()
            uploadUnsyncedTasks(unsyncedTasks) { result in
                if case .failure(let error) = result {
                    syncError = error
                }
                group.leave()
            }
        }
        
        group.enter()
        importNewTasks(remoteTasks, localTasks: localTasks) { result in
            if case .failure(let error) = result {
                syncError = error
            }
            group.leave()
        }
        
        group.notify(queue: syncQueue) { [weak self] in
            guard let self = self else { return }
            
            if let error = syncError {
                self.completeSyncOperation(success: false, error: error)
            } else {
                self.completeSyncOperation(success: true, error: nil)
            }
        }
    }
    
    private func completeSyncOperation(success: Bool, error: SyncError?) {
        
        self.isSyncing = false

        if success {
            self.toIdle()
        } else if let error = error {
            self.toError(error)
        }

        if self.pendingSyncRequest {
            self.pendingSyncRequest = false
            self.performSync()
        }
    }
    

    private func toSyncing() {

        self.isSyncing = true
        let newState = SyncState.syncing(progress: SyncState.SyncProgress(totalOperations: 0, completedOperations: 0))
        self.currentState = newState

        DispatchQueue.main.async { [weak self] in
            self?.stateSubject.send(newState)
        }
    }

    private func toIdle() {
        
        let newState = SyncState.idle
        self.currentState = newState
        
        DispatchQueue.main.async { [weak self] in
            self?.stateSubject.send(newState)
        }
    }
    
    private func toError(_ error: SyncError) {
        
        let newState = SyncState.error(error)
        self.currentState = newState
        
        DispatchQueue.main.async { [weak self] in
            self?.stateSubject.send(newState)
        }
    }
    
    private func shouldRetry(error: ApiError, attempt: Int) -> Bool {
        guard attempt < maxRetries else { return false }
        
        switch error {
        case .timeout, .noInternet, .networkError:
            return true
        case .serverError(let statusCode, _):
            return statusCode >= 500
        case .cancelled, .invalidURL, .noData, .decodingError:
            return false
        }
    }

    private func delayForAttempt(_ attempt: Int) -> TimeInterval {
        return baseRetryDelay * pow(2.0, Double(attempt))
    }
    
    private func performWithRetry<T>(
        operation: @escaping (@escaping (Result<T, ApiError>) -> Void) -> Void,
        completion: @escaping (Result<T, SyncError>) -> Void
    ) {
        func attemptOperation(attemptNumber: Int, lastError: ApiError? = nil) {
            if let error = lastError {
                if shouldRetry(error: error, attempt: attemptNumber) {
                    let delay = delayForAttempt(attemptNumber)

                    syncQueue.asyncAfter(deadline: .now() + delay) {
                        attemptOperation(attemptNumber: attemptNumber, lastError: nil)
                    }
                    return
                } else {
                    if attemptNumber >= maxRetries {
                        completion(.failure(.maxRetriesExceeded(lastError: error.localizedDescription)))
                    } else {
                        completion(.failure(mapApiErrorToSyncError(error, retryCount: attemptNumber)))
                    }
                    return
                }
            }
            
            operation { [weak self] result in
                guard let self = self else { return }
                
                switch result {
                case .success(let value):
                    completion(.success(value))
                    
                case .failure(let error):
                    self.syncQueue.async {
                        attemptOperation(attemptNumber: attemptNumber + 1, lastError: error)
                    }
                }
            }
        }
        
        attemptOperation(attemptNumber: 0)
    }
    
    private func mapApiErrorToSyncError(_ error: ApiError, retryCount: Int) -> SyncError {
        switch error {
        case .timeout, .noInternet, .networkError:
            return .networkError(description: error.localizedDescription, retryCount: retryCount)
        case .serverError(let statusCode, _):
            return .serverError(statusCode: statusCode, message: error.localizedDescription)
        case .cancelled, .invalidURL, .noData, .decodingError:
            return .dataError(description: error.localizedDescription)
        }
    }
    
    
    private func uploadUnsyncedTasks(_ tasks: [TaskModel], completion: @escaping (Result<Void, SyncError>) -> Void) {
        guard !tasks.isEmpty else {
            completion(.success(()))
            return
        }
        
        let group = DispatchGroup()
        var uploadError: SyncError?
        
        for task in tasks {
            group.enter()
            
            if task.isLocallyDeleted {
                if let apiID = task.apiID {
                    deleteTask(taskID: task.id, apiID: apiID) { result in
                        if case .failure(let error) = result {
                            uploadError = error
                        }
                        group.leave()
                    }
                } else {
                    localDB.deleteTask(task.id) { result in
                        if case .failure(let error) = result {
                            uploadError = .dataError(description: error.localizedDescription)
                        }
                        group.leave()
                    }
                }
            } else if task.apiID == nil {
                createTask(task) { result in
                    if case .failure(let error) = result {
                        uploadError = error
                    }
                    group.leave()
                }
            } else {
                updateTask(task) { result in
                    if case .failure(let error) = result {
                        uploadError = error
                    }
                    group.leave()
                }
            }
        }
        
        group.notify(queue: syncQueue) {
            if let error = uploadError {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    private func createTask(_ task: TaskModel, completion: @escaping (Result<Void, SyncError>) -> Void) {
        
        performWithRetry(operation: { [weak self] apiCompletion in
            self?.remoteAPI.add(task: task, completion: apiCompletion)
        }) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                guard let apiTask = response.values.first(where: { $0.name == task.name }) else {
                    completion(.failure(.dataError(description: "Server didn't return apiID")))
                    return
                }
                
                let apiID = apiTask.id
                self.localDB.saveTask(task, isSynced: true, apiID: apiID) { saveResult in
                    if case .failure(let error) = saveResult {
                        completion(.failure(.dataError(description: error.localizedDescription)))
                    } else {
                        completion(.success(()))
                    }
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    private func updateTask(_ task: TaskModel, completion: @escaping (Result<Void, SyncError>) -> Void) {
        guard let apiID = task.apiID else {
            completion(.failure(.dataError(description: "Task has no apiID")))
            return
        }
        
        performWithRetry(operation: { [weak self] apiCompletion in
            self?.remoteAPI.update(task: task, apiID: apiID, completion: apiCompletion)
        }) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                self.localDB.saveTask(task, isSynced: true, apiID: apiID) { saveResult in
                    if case .failure(let error) = saveResult {
                        completion(.failure(.dataError(description: error.localizedDescription)))
                    } else {
                        completion(.success(()))
                    }
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    private func deleteTask(taskID: String, apiID: String, completion: @escaping (Result<Void, SyncError>) -> Void) {
        
        performWithRetry(operation: { [weak self] apiCompletion in
            self?.remoteAPI.delete(taskID: apiID, completion: apiCompletion)
        }) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                
                self.localDB.deleteTask(taskID) { deleteResult in
                    if case .failure(let error) = deleteResult {
                        completion(.failure(.dataError(description: error.localizedDescription)))
                    } else {
                        completion(.success(()))
                    }
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    private func importNewTasks(_ remoteTasks: [TaskItemCodable], localTasks: [TaskModel], completion: @escaping (Result<Void, SyncError>) -> Void) {
        let localApiIDs = Set(localTasks.compactMap { $0.apiID })
        
        let newTasks = remoteTasks.filter { remoteTask in
            !localApiIDs.contains(remoteTask.id)
        }
        
        guard !newTasks.isEmpty else {
            completion(.success(()))
            return
        }
        
        
        localDB.saveTaskList(newTasks) { result in
            switch result {
            case .success:
                completion(.success(()))
            case .failure(let error):
                completion(.failure(.dataError(description: "Failed to import tasks: \(error.localizedDescription)")))
            }
        }
    }

}
