//
//  TaskList.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation
import Combine

final class TaskListInteractor {
    weak var presenter: TaskListInteractorOutputProtocol?
    private let tasksManager: TasksManagerProtocol

    private var cancellables: Set<AnyCancellable> = []

    init(tasksManager: TasksManagerProtocol) {
        self.tasksManager = tasksManager
        subscribeToTasksUpdates()
    }

    private func subscribeToTasksUpdates() {
        tasksManager.tasksDidChangeObservable.sink { [weak self] in
            self?.getTasks()
        }
        .store(in: &cancellables)
    }
}

//MARK: TaskListInteractorInputProtocol
extension TaskListInteractor: TaskListInteractorInputProtocol {
    func getTasks() {
        tasksManager.getTaskList() { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let tasks):
                    self?.presenter?.didFetchTasks(tasks)
                case .failure(let error):
                    self?.presenter?.didGetError(error)
                }
            }
        }
    }
}

