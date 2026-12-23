//
//  ProductNavigationHost.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 23/12/26.
//

import SwiftUI

struct ProductNavigationHost: View {

    // MARK: - Dependencies

    private let repository: any ProductRepositoryProtocol

    @State private var coordinator = ProductCoordinator()
    @State private var listViewModel: ProductListViewModel

    // MARK: - Initialization

    init(repository: any ProductRepositoryProtocol) {
        self.repository = repository

        _listViewModel = State(
            initialValue: ProductListViewModel(
                repository: repository
            )
        )
    }

    // MARK: - View

    var body: some View {

        @Bindable var navigation = coordinator

        NavigationStack(path: $navigation.path) {

            ProductListView(
                viewModel: listViewModel,
                onSelectProduct: { productID in
                    coordinator.showProductDetail(id: productID)
                }
            )
            .navigationDestination(for: ProductRoute.self) { route in

                switch route {

                case .productDetail(let id):
                    ProductDetailView(
                        productID: id,
                        repository: repository
                    )
                }
            }
        }
    }
}
