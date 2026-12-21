//
//  Untitled.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

import Foundation

struct ProductListResponse: Equatable, Sendable {

    let products: [Product]
    let total: Int
    let skip: Int
    let limit: Int
}
