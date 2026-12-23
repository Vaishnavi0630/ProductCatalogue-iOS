//
//  MockNetworkService.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import Foundation
@testable import ProductCatalogue

@MainActor
final class MockNetworkService: NetworkServiceProtocol {

    var result: Result<Data, NetworkError>!

    func request<T: Decodable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type
    ) async throws -> T {

        let data = try result.get()

        return try JSONDecoder().decode(
            responseType,
            from: data
        )
    }
}
