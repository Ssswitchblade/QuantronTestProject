//
//  TaskAPIModel.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

struct TaskItemCodable: Codable {
    let id, name: String
    let completed: Bool
    let photoBase64: String?
    let date: String
}
