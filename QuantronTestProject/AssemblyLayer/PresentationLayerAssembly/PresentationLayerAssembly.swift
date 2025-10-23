//
//  PresentationLayerAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation

final class PresentationLayerAssembly: AssemblyProtocol {
    
    func assemble(container: ContainerProtocol) {
        container.register(ViewModulesAssemblyProtocol.self) { resolver in
            ViewModulesAssembly(resolver: resolver)
        }

        container.register(RootCoordinatorProtocol.self, scope: .container) { resolver in
            RootCoordinator(modulesAssembly: resolver.resolve(ViewModulesAssemblyProtocol.self))
        }
    }
}
