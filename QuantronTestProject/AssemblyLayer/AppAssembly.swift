//
//  AppAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation

final class AppAssembly: AssemblyProtocol {
    
    func assemble(container: ContainerProtocol) {
        let assemblies = makeAssemblies()
        assemblies.forEach {
            $0.assemble(container: container)
        }
    }
}

private extension AppAssembly {
    
    func makeAssemblies() -> [AssemblyProtocol] {
        [
            PresentationLayerAssembly(),
            BusinessLogicLayerAssembly(),
            CoreLayerAssembly(),
        ]
    }
}
