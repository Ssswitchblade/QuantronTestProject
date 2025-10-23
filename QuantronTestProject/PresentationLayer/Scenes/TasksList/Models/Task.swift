//
//  Task.swift
//  QuantronTestProject
//
//  Created by Assistant on 19.10.2025.
//

import Foundation

enum TaskStatus {
    case todo
    case inProgress
    case done
    
    var title: String {
        switch self {
        case .todo: return "Не выполнена"
        case .inProgress: return "В процессе"
        case .done: return "Выполнена"
        }
    }
}

struct Task {
    let id: String
    let name: String
    let completed: Bool
    let photoBase64: String?
    let date: Date
    
    var status: TaskStatus {
        return completed ? .done : .todo
    }
    
    var title: String {
        return name
    }
}

