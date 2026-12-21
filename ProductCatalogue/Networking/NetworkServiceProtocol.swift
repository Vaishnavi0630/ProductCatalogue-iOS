//
//  NetworkServiceProtocol.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

// MARK: Networking contract, enabling dependency injection and mocking

import Foundation

protocol NetworkServiceProtocol: Sendable {

    func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type
    ) async throws -> T
}
