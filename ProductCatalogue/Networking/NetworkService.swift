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

                decoder.dateDecodingStrategy = .custom { decoder in
                    let container = try decoder.singleValueContainer()
                    let dateString = try container.decode(String.self)

                    let fractionalFormatter = ISO8601DateFormatter()
                    fractionalFormatter.formatOptions = [
                        .withInternetDateTime,
                        .withFractionalSeconds
                    ]

                    let standardFormatter = ISO8601DateFormatter()
                    standardFormatter.formatOptions = [
                        .withInternetDateTime
                    ]

                    if let date = fractionalFormatter.date(from: dateString)
                        ?? standardFormatter.date(from: dateString) {
                        return date
                    }

                    throw DecodingError.dataCorruptedError(
                        in: container,
                        debugDescription: "Invalid ISO 8601 date: \(dateString)"
                    )
                }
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
