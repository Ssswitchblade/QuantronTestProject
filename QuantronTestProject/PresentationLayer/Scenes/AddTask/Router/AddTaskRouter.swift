//
//  AddTaskRouter.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 20.10.2025.
//

import UIKit

final class AddTaskRouter {

    weak var viewController: UIViewController?

}

//MARK: AddTaskRouterInput
extension AddTaskRouter: AddTaskRouterInput {
    func closeVC() {
        viewController?.navigationController?.popViewController(animated: true)
    }
}
