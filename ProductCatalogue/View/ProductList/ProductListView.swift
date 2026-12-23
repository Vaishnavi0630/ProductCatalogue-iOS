//
//  ProductListView.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import SwiftUI

struct ProductListView: View {

    // MARK: - Dependencies

    @State private var viewModel: ProductListViewModel
    private let repository: any ProductRepositoryProtocol
    // MARK: - Initialization

    init(repository: any ProductRepositoryProtocol) {
        self.repository = repository

        _viewModel = State(
            initialValue: ProductListViewModel(repository: repository)
        )
    }
    // MARK: - View

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.products.isEmpty {
                    ProgressView("Loading products...")
                } else if viewModel.products.isEmpty {
                    errorView
                } else {
                    productList
                }
            }
            .navigationTitle("Products")
            .task {
                await viewModel.loadProducts()
            }
            .navigationDestination(for: Int.self) { productID in
                ProductDetailView(
                    productID: productID,
                    repository: repository
                )
            }
        }
    }

    // MARK: - Subviews

    private var errorView: some View {
        VStack(spacing: 12) {
            Text(
                viewModel.initialErrorMessage
                    ?? "Something went wrong."
            )
            .multilineTextAlignment(.center)
            Button("Retry") {
                Task {
                    await viewModel.retryInitialLoading()
                }
            }
        }
    }

    private var productList: some View {
        List {
            ForEach(viewModel.products) { product in
                NavigationLink(value: product.id) {
                    ProductRowView(product: product)
                }
                .onAppear {
                    guard product.id == viewModel.products.last?.id else {
                        return
                    }

                    Task {
                        await viewModel.loadMoreProducts()
                    }
                }
            }

            if viewModel.isLoadingMore {
                HStack {
                    Spacer()
                    ProgressView("Loading more products...")
                    Spacer()
                }
                .listRowSeparator(.hidden)
            }

            if let errorMessage = viewModel.paginationErrorMessage {
                paginationErrorView(errorMessage)
            }
        }
    }

    private func paginationErrorView(_ message: String) -> some View {
        VStack(spacing: 8) {
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Retry loading more") {
                Task {
                    await viewModel.retryLoadingMore()
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .listRowSeparator(.hidden)
    }
}
