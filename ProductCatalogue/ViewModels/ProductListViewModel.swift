//
//  ProductListViewModel.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProductListViewModel {
    // MARK: - Dependencies
    private let repository: any ProductRepositoryProtocol
    // MARK: - View State
    private(set) var products: [Product] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?
    var hasMoreProducts: Bool {
        currentSkip < totalProducts
    }
    // MARK: - Pagination
    private let pageSize = 20
    private var currentSkip = 0
    private var totalProducts = 0
    // MARK: - Initialization
    init(repository: any ProductRepositoryProtocol) {
        self.repository = repository
    }
    // MARK: - Initial Loading
    func loadProducts() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
        }
        do {
            let response = try await repository.fetchProducts(
                limit: pageSize,
                skip: 0
            )
            products = response.products
            currentSkip = response.products.count
            totalProducts = response.total
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    // MARK: - Pagination
    func loadMoreProducts() async {
        guard !isLoading,
              !isLoadingMore,
              !products.isEmpty,
              currentSkip < totalProducts else {
            return
        }
        isLoadingMore = true
        defer {
            isLoadingMore = false
        }
        do {
            let response = try await repository.fetchProducts(
                limit: pageSize,
                skip: currentSkip
            )
            products.append(contentsOf: response.products)
            currentSkip += response.products.count
            totalProducts = response.total
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    // MARK: - Retry
    func retryLoading() async {
        if products.isEmpty {
            await loadProducts()
        } else {
            await loadMoreProducts()
        }
    }
}
