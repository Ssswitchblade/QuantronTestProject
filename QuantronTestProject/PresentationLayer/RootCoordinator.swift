//
//  RootCoordinator.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

protocol RootCoordinatorProtocol: AnyObject {
    func setUpUIWindow(_ window: UIWindow?)
    func goToTaskListScreen()
}

final class RootCoordinator: RootCoordinatorProtocol {

    private var window: UIWindow?
    private let modulesAssembly: ViewModulesAssemblyProtocol
    
    init(modulesAssembly: ViewModulesAssemblyProtocol) {
        self.modulesAssembly = modulesAssembly
    }

    func setUpUIWindow(_ window: UIWindow?) {
        self.window = window
    }

    func goToTaskListScreen() {
        guard let window else {
            fatalError("Root UIWindow is nill")
        }

        let mainModule: TaskListModuleAssembly = modulesAssembly.makeAssembly(for: .taskList)
        let result = mainModule.assemble()
        let nc = UINavigationController(rootViewController: result)
        window.rootViewController = nc
    }

}

