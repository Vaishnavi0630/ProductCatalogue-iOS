//
//  AppContainer.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import Foundation

// MARK: Composition Root - Creates and connects objects

@MainActor
final class AppContainer {

    let productRepository: any ProductRepositoryProtocol

    init() {
        let networkService = NetworkService()

        self.productRepository = ProductRepository(
            networkService: networkService
        )
    }
}
