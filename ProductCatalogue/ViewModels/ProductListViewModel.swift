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
    private(set) var initialErrorMessage: String?
    private(set) var paginationErrorMessage: String?

    // MARK: - Pagination

    private let pageSize = 20
    private var currentSkip = 0
    private var totalProducts = 0

    var hasMoreProducts: Bool {
        currentSkip < totalProducts
    }

    // MARK: - Initialization

    init(repository: any ProductRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Initial Loading

    func loadProducts() async {
        guard !isLoading, !isLoadingMore else {
            return
        }

        isLoading = true
        initialErrorMessage = nil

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
            initialErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Pagination

    func loadMoreProducts() async {
        guard !isLoading,
              !isLoadingMore,
              !products.isEmpty,
              hasMoreProducts else {
            return
        }

        isLoadingMore = true
        paginationErrorMessage = nil

        defer {
            isLoadingMore = false
        }

        do {
            let response = try await repository.fetchProducts(
                limit: pageSize,
                skip: currentSkip
            )

            guard !response.products.isEmpty else {
                totalProducts = currentSkip
                return
            }

            products.append(contentsOf: response.products)
            currentSkip += response.products.count
            totalProducts = response.total
        } catch {
            paginationErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Retry

    func retryInitialLoading() async {
        await loadProducts()
    }

    func retryLoadingMore() async {
        await loadMoreProducts()
    }
}
