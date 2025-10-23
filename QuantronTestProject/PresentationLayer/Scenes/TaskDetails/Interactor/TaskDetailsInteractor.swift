//
//  TaskDetailsInteractor.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation

final class TaskDetailsInteractor {

    weak var presenter: TaskDetailsInteractorOutputProtocol?

    private let taskId: String
    private var task: TaskModel?

    private let tasksManager: TasksManagerProtocol

    init(taskId: String, taskManager: TasksManagerProtocol) {
        self.taskId = taskId
        self.tasksManager = taskManager
    }
}

//MARK: TaskDetailsInteractorInputProtocol
extension TaskDetailsInteractor: TaskDetailsInteractorInputProtocol {
    func getTask() {
        tasksManager.getTask(id: taskId) { [weak self] result in
            switch result {
            case .success(let model):
                self?.task = model
                self?.presenter?.didGetTask(model)
            case .failure(let error):
                self?.presenter?.didGetError(error)
            }
        }
    }

    func saveTaskChanges(name: String, image: String?, isCompleted: Bool, isLocallyDeleted: Bool) {
        let newModel = TaskModel(
            id: taskId,
            name: name,
            completed: isCompleted,
            photoBase64: image,
            date: task?.date ?? Date().formatted(),
            isLocallyDeleted: isLocallyDeleted,
            apiID: task?.apiID,
            isSynced: task?.isSynced ?? false
        )
        
        tasksManager.updateTask(newModel) { [weak self] result in
            if isLocallyDeleted {
                self?.presenter?.didDeleteTask(result)
            } else {
                self?.presenter?.didUpdateTask(result)
            }
            
        }
    }
}
