//
//  TaskDetailsInteractorInputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

protocol TaskDetailsInteractorInputProtocol {
    func getTask()
    func saveTaskChanges(name: String, image: String?, isCompleted: Bool, isLocallyDeleted: Bool)
}
