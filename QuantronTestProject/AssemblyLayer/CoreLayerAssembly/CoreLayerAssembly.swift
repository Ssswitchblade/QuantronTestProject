//
//  CoreLayerAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation

final class CoreLayerAssembly: AssemblyProtocol {

    func assemble(container: ContainerProtocol) {
        container.register(ApiClientProtocol.self, scope: .container) { resolver in
            ApiClient()
        }

    }
}
