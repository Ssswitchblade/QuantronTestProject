//
//  NetworkConnectionService.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 21.10.2025.
//

import Foundation
import Network
import Combine

protocol NetworkMonitorServiceProtocol {
    /// Паблишер, уведомляющий об изменении состояния подключения
    var connectionPublisher: AnyPublisher<Bool, Never> { get }
    
    /// Текущее состояние подключения (true — интернет есть)
    var isConnected: Bool { get }
}

final class NetworkMonitorService: NetworkMonitorServiceProtocol {

    var connectionPublisher: AnyPublisher<Bool, Never> {
        connectionSubject.eraseToAnyPublisher()
    }

    var isConnected: Bool {
        connectionSubject.value
    }
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitorQueue")
    private let connectionSubject = CurrentValueSubject<Bool, Never>(true)

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            self?.connectionSubject.send(isConnected)
        }
        monitor.start(queue: queue)
    }
    
    deinit {
        monitor.cancel()
    }
}
