//
//  TasksAPIService.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

protocol TasksAPIServiceProtocol {
    func getTaskList( completion: @escaping (Result<[TaskItemCodable], ApiError>) -> Void)
    func update(task: TaskModel, apiID: String, completion: @escaping (Result<Void, ApiError>) -> Void)
    func delete(taskID: String, completion: @escaping (Result<Void, ApiError>) -> Void)
    func add(task: TaskModel, completion: @escaping (Result<TasksResponceType, ApiError>) -> Void)
}

final class TasksAPIService: TasksAPIServiceProtocol {

    private let apiClient: ApiClientProtocol

    init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
    }

    func getTaskList(completion: @escaping (Result<[TaskItemCodable], ApiError>) -> Void) {
        let path = "getTasks"
        apiClient.request(
            path,
            method: .post,
            query: nil,
            body: nil,
            headers: nil,
            responseType: TasksResponceType.self
        ) { result in
            switch result {
            case .success(let response):
                let tasks: [TaskItemCodable] = response.values
                completion(.success(tasks))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func update(task: TaskModel, apiID: String, completion: @escaping (Result<Void, ApiError>) -> Void) {
        let path = "updateTask"
        let sendModel = TaskSendAPIModel(task: task, apiID: apiID)
        apiClient.request(
            path,
            method: .post,
            query: nil,
            body: sendModel,
            headers: nil,
            responseType: TasksResponceType.self) { result in
                switch result {
                case .success:
                    completion(.success(()))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    func delete(taskID: String, completion: @escaping (Result<Void, ApiError>) -> Void) {
        let path = "deleteTask" // Fixed: was "updateTask"
        apiClient.request(
            path,
            method: .delete,
            query: nil,
            body: nil,
            headers: nil,
            responseType: TasksResponceType.self) { result in
                switch result {
                case .success:
                    completion(.success(()))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }

    func add(task: TaskModel, completion: @escaping (Result<TasksResponceType, ApiError>) -> Void) {
        // Fixed: use actual task data instead of hardcoded values
        let body = TaskSendAPIModel(task: task, apiID: "")
        let path = "addTask"
        apiClient.request(
            path,
            method: .post,
            query: nil,
            body: body,
            headers: nil,
            responseType: TasksResponceType.self
        ) { result in
            switch result {
            case .success(let result):
                completion(.success(result))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

struct TasksResponceType: Codable {
    let values: [TaskItemCodable]
}

struct TaskSendAPIModel : Codable {
    let id: String
    let name: String
    let photoBase64: String
    let completed: Bool

    init(task: TaskModel, apiID: String) {
        self.id = apiID
        self.name = task.name
        self.photoBase64 = task.photoBase64 ?? ""
        self.completed = task.completed
    }
}
