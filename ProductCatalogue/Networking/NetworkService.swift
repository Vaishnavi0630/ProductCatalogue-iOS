//
//  NetworkService.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

// MARK: Actual API execution using URLSession, async/await and JSON decoding
import Foundation

@MainActor
final class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    init(session: URLSession = .shared) {
        self.session = session
    }

    func request<T: Decodable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type
    ) async throws -> T {

        guard let request = endpoint.makeURLRequest() else {
            throw NetworkError.invalidURL
        }

        do {

            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.httpError(
                    statusCode: httpResponse.statusCode
                )
            }
            do {
                let decoder = JSONDecoder()
                return try decoder.decode(responseType, from: data)
            } catch {
                    throw NetworkError.decodingFailed
            }
        } catch let error as NetworkError {

            throw error
        } catch {

            throw NetworkError.requestFailed(
                message: error.localizedDescription
            )
        }
    }
}
