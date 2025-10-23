//
//  TaskListAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

final class TaskListModuleAssembly {

    private let resolver: ResolverProtocol

    init(resolver: ResolverProtocol) {
        self.resolver = resolver
    }

    func assemble() -> UIViewController {
        let vc = TaskListViewController()
        let interactor = TaskListInteractor(tasksManager: resolver.resolve(TasksManagerProtocol.self))
        let presenter = TaskListPresenter()
        let router = TaskListRouter(viewModules: resolver.resolve(ViewModulesAssemblyProtocol.self))

        vc.presenter = presenter
        vc.imageProcessingService = resolver.resolve(ImageProcessingServiceProtocol.self)
        presenter.interactor = interactor
        presenter.view = vc
        presenter.router = router
        interactor.presenter = presenter
        router.viewController = vc
        return vc
    }

}
