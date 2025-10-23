//
//  AddTaskViewInputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

protocol AddTaskViewInputProtocol: AnyObject {
    func showSuccess()
    func showError(message: String)
    func showAlert(title: String, message: String)
    func showAlert(title: String, message: String, with complition: @escaping () -> Void) 
}
