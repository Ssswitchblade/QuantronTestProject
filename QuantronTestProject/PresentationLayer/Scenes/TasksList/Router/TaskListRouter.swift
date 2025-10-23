//
//  TasksListRouter.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

final class TaskListRouter {

    private let viewModules: ViewModulesAssemblyProtocol
    weak var viewController: UIViewController?

    init(viewModules: ViewModulesAssemblyProtocol) {
        self.viewModules = viewModules
    }
}

//MARK: TaskListRouterInputProtocol
extension TaskListRouter: TaskListRouterInputProtocol {
    func openAddTask() {
        let assembly: AddTaskModuleAssembly = viewModules.makeAssembly(for: .addTask)
        let result = assembly.assemble()
        viewController?.navigationController?.pushViewController(result, animated: true)
    }

    func openTaskDetails(id: String) {
        let assembly: TaskDetailsModuleAssembly = viewModules.makeAssembly(for: .taskDetails(id))
        let result = assembly.assemble()
        viewController?.navigationController?.pushViewController(result, animated: true)
    }
}
