//
//  APIClient.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

import Foundation

protocol ApiClientProtocol {
    func request<T: Decodable>(
        _ path: String,
        method: HTTPMethod,
        query: [String: String]?,
        body: Encodable?,
        headers: [String: String]?,
        responseType: T.Type,
        completion: @escaping (Result<T, ApiError>) -> Void
    )
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

enum ApiError: Error {
    case invalidURL
    case noData
    case decodingError(Error)
    case serverError(statusCode: Int, data: Data?)
    case cancelled
    case timeout
    case noInternet
    case networkError(Error)
}

final class ApiClient: ApiClientProtocol {

    private let baseURL: URL
    private let session: URLSession
    private let decoder = JSONDecoder()

    private static let defaultBaseURL = URL(string: "http://0.0.0.0:8080/api")!
    
    private static func makeDefaultSession() -> URLSession {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        config.waitsForConnectivity = true
        config.httpMaximumConnectionsPerHost = 6
        config.requestCachePolicy = .useProtocolCachePolicy
        config.urlCache = URLCache(
            memoryCapacity: 20 * 1024 * 1024,
            diskCapacity: 100 * 1024 * 1024,
            diskPath: "api-urlcache")
        return URLSession(configuration: config)
    }
    
    // MARK: - Inits
    init(baseURL: URL = ApiClient.defaultBaseURL, session: URLSession = ApiClient.makeDefaultSession()) {
        self.baseURL = baseURL
        self.session = session
    }
    
    convenience init() {
        self.init(baseURL: ApiClient.defaultBaseURL, session: ApiClient.makeDefaultSession())
    }
    
    func request<T: Decodable>(
        _ path: String,
        method: HTTPMethod = .get,
        query: [String: String]?,
        body: Encodable?,
        headers: [String: String]?,
        responseType: T.Type,
        completion: @escaping (Result<T, ApiError>) -> Void
    ) {
        // Формируем URL
        guard
            var components = URLComponents(
                url: baseURL.appendingPathComponent(path),
                resolvingAgainstBaseURL: false
            )
        else {
            completion(.failure(.invalidURL))
            return
        }
        if let query = query {
            components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = components.url else {
            completion(.failure(.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        headers?.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        if request.value(forHTTPHeaderField: "Accept") == nil {
            request.setValue("application/json", forHTTPHeaderField: "Accept")
        }
        
        if let body = body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            do {
                request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
            } catch {
                completion(.failure(.networkError(error)))
                return
            }
        }

        session.dataTask(with: request) { [weak self] data, response, error in
            guard let self else { return }
            
            if let error = error {
                let mappedError: ApiError
                if let urlError = error as? URLError {
                    switch urlError.code {
                    case .cancelled:
                        mappedError = .cancelled
                    case .timedOut:
                        mappedError = .timeout
                    case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
                        mappedError = .noInternet
                    default:
                        mappedError = .networkError(urlError)
                    }
                } else {
                    mappedError = .networkError(error)
                }
                DispatchQueue.main.async { completion(.failure(mappedError)) }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse,
                  let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }
            
            guard (200..<300).contains(httpResponse.statusCode) else {
                DispatchQueue.main.async {
                    completion(.failure(.serverError(statusCode: httpResponse.statusCode, data: data)))
                }
                return
            }
            
            do {
                let decoded = try self.decoder.decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decoded))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError(error)))
                }
            }
        }.resume()
    }
}

private struct AnyEncodable: Encodable {
    private let encodeFunc: (Encoder) throws -> Void
    init<T: Encodable>(_ value: T) {
        self.encodeFunc = value.encode
    }
    func encode(to encoder: Encoder) throws {
        try encodeFunc(encoder)
    }
}
