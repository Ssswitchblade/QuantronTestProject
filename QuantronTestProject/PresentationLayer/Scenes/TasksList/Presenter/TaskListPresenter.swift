//
//  TasksListPresenter.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation

final class TaskListPresenter {

    var interactor: TaskListInteractorInputProtocol!
    weak var view: TaskListViewInputProtocol?
    var router: TaskListRouterInputProtocol!
}

//MARK: TaskListInteractorOutputProtocol
extension TaskListPresenter: TaskListInteractorOutputProtocol {
    func didFetchTasks(_ tasks: [TaskModel]) {
        view?.showTasks(tasks)
    }

    func didGetError(_ error: Error) {
        view?.showAlert(title: "Ошибка!", message: error.localizedDescription)
    }

}

//MARK: TaskListViewOutputProtocol
extension TaskListPresenter: TaskListViewOutputProtocol {

    func viewDidLoad() {
        interactor.getTasks()
    }
    
    func didTapAddTask() {
        router.openAddTask()
    }

    func didSelectTask(with id: String) {
        router.openTaskDetails(id: id)
    }
    
    func didDeleteTask(with id: String) {
        // Delete task through interactor
        // For now, just navigate to details where user can delete
        router.openTaskDetails(id: id)
    }
}
