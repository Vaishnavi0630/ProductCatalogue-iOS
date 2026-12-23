//
//  MockProductRepository.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import Foundation
@testable import ProductCatalogue

enum MockRepositoryError: Error, LocalizedError {
    case expectedFailure

    var errorDescription: String? {
        "Mock repository error."
    }
}

@MainActor
final class MockProductRepository: ProductRepositoryProtocol {

    private var productsResults: [
        Result<ProductListResponse, MockRepositoryError>
    ]
    private let productDetailResult: Result<ProductDetail, MockRepositoryError>

    private(set) var fetchProductsCallCount = 0
    private(set) var fetchProductCallCount = 0

    init(productsResults: [
        Result<ProductListResponse, MockRepositoryError>],
         productDetailResult: Result<ProductDetail, MockRepositoryError
        >
    ) {
        self.productsResults = productsResults
        self.productDetailResult = productDetailResult
    }

    func fetchProducts(
        limit: Int,
        skip: Int
    ) async throws -> ProductListResponse {
        let resultIndex = min(
               fetchProductsCallCount,
               productsResults.count - 1
           )

           fetchProductsCallCount += 1

           return try productsResults[resultIndex].get()
    }

    func fetchProduct(
        id: Int
    ) async throws -> ProductDetail {
        fetchProductCallCount += 1
        return try productDetailResult.get()
    }
}
