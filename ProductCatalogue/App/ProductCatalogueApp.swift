//
//  ProductCatalogueApp.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

import SwiftUI

@main
struct ProductCatalogueApp: App {
    private let appContainer = AppContainer()

    var body: some Scene {
        WindowGroup {
            ProductNavigationHost(repository: appContainer.productRepository)
        }
    }
}
