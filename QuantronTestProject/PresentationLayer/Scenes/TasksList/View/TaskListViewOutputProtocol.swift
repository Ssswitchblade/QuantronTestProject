//
//  TasksListViewOutputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

protocol TaskListViewOutputProtocol {
    func viewDidLoad()
    func didTapAddTask()
    func didSelectTask(with id: String)
}
