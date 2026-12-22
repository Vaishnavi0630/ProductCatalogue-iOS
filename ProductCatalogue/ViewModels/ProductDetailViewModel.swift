//
//  ProductDetailViewModel.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProductDetailViewModel {

    // MARK: - Dependencies

    private let repository: any ProductRepositoryProtocol
    private let productID: Int

    // MARK: - View State

    private(set) var product: ProductDetail?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    // MARK: - Initialization

    init(
        productID: Int,
        repository: any ProductRepositoryProtocol
    ) {
        self.productID = productID
        self.repository = repository
    }

    // MARK: - Loading

    func loadProduct() async {
        guard !isLoading else {
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            product = try await repository.fetchProduct(id: productID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Retry

    func retryLoading() async {
        await loadProduct()
    }
}
