//
//  ViewModulesAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

enum ViewModule {
    case taskList
    case taskDetails(String)
    case addTask
}


protocol ViewModulesAssemblyProtocol {
    func makeAssembly<Assembly>(for module: ViewModule) -> Assembly
}

final class ViewModulesAssembly: ViewModulesAssemblyProtocol {
    
    private let resolver: ResolverProtocol
    
    init(resolver: ResolverProtocol) {
        self.resolver = resolver
    }

    func makeAssembly<Assembly>(for module: ViewModule) -> Assembly {
        switch module {
        case .taskList:
            guard let assembly = TaskListModuleAssembly(resolver: resolver) as? Assembly else {
                fatalError("Failed to cast")
            }
            return assembly
        case .taskDetails(let id):
            guard let assembly = TaskDetailsModuleAssembly(resolver: resolver, id: id) as? Assembly else {
                fatalError("Failed to cast")
            }
            return assembly
        case .addTask:
            guard let assembly = AddTaskModuleAssembly(resolver: resolver) as? Assembly else {
                fatalError("Failed to cast")
            }
            return assembly
        }
    }
    
}
