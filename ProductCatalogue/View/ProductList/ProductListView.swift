//
//  ProductListView.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import SwiftUI

struct ProductListView: View {

    // MARK: - Dependencies

    let viewModel: ProductListViewModel
    let onSelectProduct: (Int) -> Void

    // MARK: - View

    var body: some View {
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
    }

    // MARK: - Subviews

    private var errorView: some View {
        VStack(spacing: 12) {
            Text(
                viewModel.initialErrorMessage
                    ?? "Something went wrong."
            )

            Button("Retry") {
                Task {
                    await viewModel.retryInitialLoading()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var productList: some View {
        List {
            ForEach(viewModel.products) { product in

                Button {
                    onSelectProduct(product.id)
                } label: {
                    ProductRowView(product: product)
                }
                .buttonStyle(.plain)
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
