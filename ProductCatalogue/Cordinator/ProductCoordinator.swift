//
//  ProductCoordinator.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 23/12/26.
//

import Foundation
import Observation

enum ProductRoute: Hashable {
    case productDetail(id: Int)
}

@MainActor
@Observable
final class ProductCoordinator {

    // MARK: - Navigation State

    var path: [ProductRoute] = []

    // MARK: - Navigation Methods

    func showProductDetail(id: Int) {
        path.append(.productDetail(id: id))
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
