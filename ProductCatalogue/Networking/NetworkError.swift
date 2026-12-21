//
//  NetworkError.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

// MARK: Errors such as invalid URL, invalid response, HTTP failure and decoding failure

import Foundation

enum NetworkError: Error, LocalizedError, Sendable {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed
    case requestFailed(message: String)
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .httpError(let statusCode):
            return "The server returned an error. Status code: \(statusCode)."
        case .decodingFailed:
            return "Unable to process the server response."
        case .requestFailed(let message):
            return message
        }
    }
}
