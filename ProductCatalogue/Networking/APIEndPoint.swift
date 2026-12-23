//
//  APIEndPoint.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

// MARK: API endpoint and request construction

import Foundation

enum APIEndpoint: Sendable {
    case products(limit: Int, skip: Int)
    case product(id: Int)
    func makeURLRequest() -> URLRequest? {
        var components = URLComponents(string: "https://dummyjson.com")
        switch self {
        case .products(let limit, let skip):
            components?.path = "/products"
            components?.queryItems = [
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "skip", value: String(skip))
                // Added for testing purpose
                // URLQueryItem(name: "delay", value: "2000")
            ]
        case .product(let id):
            components?.path = "/products/\(id)"
            // Added for testing purpose
//            components?.queryItems = [
//                URLQueryItem(name: "delay", value: "2000")
//            ]
        }
        guard let url = components?.url else {
            return nil
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        return request
    }
}
