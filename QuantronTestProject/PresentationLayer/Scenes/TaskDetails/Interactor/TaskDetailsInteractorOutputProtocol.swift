//
//  TaskDetailsInteractorOutputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

protocol TaskDetailsInteractorOutputProtocol: AnyObject {
    func didGetTask(_ model: TaskModel)
    func didUpdateTask(_ result: Result<Void, Error>)
    func didDeleteTask(_ result: Result<Void, any Error>)
    func didGetError(_ error: Error)
}
