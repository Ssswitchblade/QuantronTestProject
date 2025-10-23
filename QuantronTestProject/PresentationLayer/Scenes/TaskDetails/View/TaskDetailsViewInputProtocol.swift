//
//  TaskDetailsViewInputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

protocol TaskDetailsViewInputProtocol: AnyObject {
    func configureWithTask(name: String, image: UIImage?, isCompleted: Bool)
    func showAlert(title: String, message: String)
    func showAlert(title: String, message: String, with complition: @escaping () -> Void)
//    func showSuccess(message: String)
//    func showError(message: String)
//    func showDeleteConfirmation(completion: @escaping () -> Void)
}
