//
//  AddTaskAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

import UIKit

final class AddTaskModuleAssembly {

    private let resolver: ResolverProtocol

    init(resolver: ResolverProtocol) {
        self.resolver = resolver
    }

    func assemble() -> UIViewController {
        let vc = AddTaskViewController()
        let interactor = AddTaskInteractor(tasksManager: resolver.resolve(TasksManagerProtocol.self))
        let presenter = AddTaskPresenter()
        let router = AddTaskRouter()

        vc.presenter = presenter
        presenter.interactor = interactor
        presenter.view = vc
        presenter.router = router
        interactor.presenter = presenter
        router.viewController = vc
        return vc
    }
}
