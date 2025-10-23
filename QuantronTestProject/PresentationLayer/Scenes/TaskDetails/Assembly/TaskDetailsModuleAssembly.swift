//
//  AddTaskMosuleAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

final class TaskDetailsModuleAssembly {

    private let resolver: ResolverProtocol
    private let id: String

    init(resolver: ResolverProtocol, id: String) {
        self.resolver = resolver
        self.id = id
    }

    func assemble() -> UIViewController {
        let vc = TaskDetailsViewController()
        let interactor = TaskDetailsInteractor(taskId: id, taskManager: resolver.resolve(TasksManagerProtocol.self))
        let presenter = TaskDetailsPresenter()
        let router = TaskDetailsRouter()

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
