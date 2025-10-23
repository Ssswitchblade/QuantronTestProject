//
//  AddTaskInteractor.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

import Foundation

final class AddTaskInteractor {

    var presenter: AddTaskInteractorOutputProtocol!

    private let tasksManager: TasksManagerProtocol

    init(tasksManager: TasksManagerProtocol) {
        self.tasksManager = tasksManager
    }
}

//MARK: AddTaskInteractorInputProtocol
extension AddTaskInteractor: AddTaskInteractorInputProtocol {

    func createTask(name: String, imageBase64: String?) {
        let task = TaskModel(
            id: UUID().uuidString,
            name: name,
            completed: false,
            photoBase64: imageBase64,
            date: Date().formatted(),
            isLocallyDeleted: false,
            apiID: nil,
            isSynced: false
        )

        tasksManager.addTask(task) { [weak self] result in
            self?.presenter.didAddTask(result)
        }
    }

}
