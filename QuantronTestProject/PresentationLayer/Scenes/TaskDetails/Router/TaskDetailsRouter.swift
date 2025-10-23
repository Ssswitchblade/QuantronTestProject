//
//  TaskDetailsRouter.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 20.10.2025.
//

import UIKit

final class TaskDetailsRouter {

    weak var viewController: UIViewController?

}

//MARK: AddTaskRouterInput
extension TaskDetailsRouter: TaskDetailsRouterInputProtocol {
    func closeVC() {
        viewController?.navigationController?.popViewController(animated: true)
    }
}
