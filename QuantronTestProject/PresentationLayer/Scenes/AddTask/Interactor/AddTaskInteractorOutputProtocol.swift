//
//  AddTaskInteractorOutputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

protocol AddTaskInteractorOutputProtocol: AnyObject {
    func didAddTask(_ result: Result<Void, Error>)
}
