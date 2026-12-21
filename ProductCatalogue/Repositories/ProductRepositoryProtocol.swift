//
//  ProductRepositoryProtocol.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

import Foundation

protocol ProductRepositoryProtocol: Sendable {

    func fetchProducts(
        limit: Int,
        skip: Int
    ) async throws -> ProductListResponse

    func fetchProduct(
        id: Int
    ) async throws -> ProductDetail
}
