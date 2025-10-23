//
//  TaskModel.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

import Foundation

nonisolated struct TaskModel: Hashable {
    let id, name: String
    let completed: Bool
    let photoBase64: String?
    let date: String
    let isLocallyDeleted: Bool
    let apiID: String?
    let isSynced: Bool
}

extension TaskModel {
    init(dbModel: TaskDBModel) {
        self.id = dbModel.id
        self.name = dbModel.name
        self.completed = dbModel.completed
        self.photoBase64 = dbModel.photoBase64
        self.date = dbModel.date
        self.isLocallyDeleted = dbModel.isLocallyDeleted
        self.apiID = dbModel.apiID
        self.isSynced = dbModel.isSynced
    }

    init(apiModel: TaskItemCodable) {
        self.id = UUID().uuidString
        self.name = apiModel.name
        self.completed = apiModel.completed
        self.photoBase64 = apiModel.photoBase64
        self.date = apiModel.date
        self.isLocallyDeleted = false
        self.apiID = apiModel.id
        self.isSynced = true
    }
}
