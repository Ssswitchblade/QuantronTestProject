//
//  BusinessLayerAssembly.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import Foundation

final class BusinessLogicLayerAssembly: AssemblyProtocol {

    func assemble(container: ContainerProtocol) {
        container.register(TasksDBServiceProtocol.self) { resolver in
            return TasksDBService(dataWorker: CoreDataWorker())
        }

        container.register(TasksAPIServiceProtocol.self) { resolver in
            return TasksAPIService(apiClient: resolver.resolve(ApiClientProtocol.self))
        }
        
        container.register(NetworkMonitorServiceProtocol.self, scope: .container) { _ in
            return NetworkMonitorService()
        }
        
        // Register image services
        container.register(ImageCacheServiceProtocol.self, scope: .container) { _ in
            return ImageCacheService()
        }
        
        container.register(ImageProcessingServiceProtocol.self, scope: .container) { resolver in
            return ImageProcessingService(
                imageCache: resolver.resolve(ImageCacheServiceProtocol.self)
            )
        }
        
        // Register TasksSyncManager
        container.register(TasksSyncManagerProtocol.self, scope: .container) { resolver in
            return TasksSyncManager(
                localDB: resolver.resolve(TasksDBServiceProtocol.self),
                remoteAPI: resolver.resolve(TasksAPIServiceProtocol.self),
                networkMonitor: resolver.resolve(NetworkMonitorServiceProtocol.self)
            )
        }

        // Register TasksManager with TasksSyncManager dependency
        container.register(TasksManagerProtocol.self, scope: .container) { resolver in
            return TasksManager(
                tasksDBService: resolver.resolve(TasksDBServiceProtocol.self),
                syncManager: resolver.resolve(TasksSyncManagerProtocol.self)
            )
        }
    }
}
