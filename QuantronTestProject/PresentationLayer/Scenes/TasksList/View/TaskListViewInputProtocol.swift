//
//  TasksListViewInputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation

protocol TaskListViewInputProtocol: AnyObject {
    func showTasks(_ tasks: [TaskModel])
    func showAlert(title: String, message: String)
}
