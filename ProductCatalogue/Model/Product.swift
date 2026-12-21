//
//  Product.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

import Foundation

struct Product: Identifiable, Equatable, Sendable {

    let id: Int
    let title: String
    let price: Double
    let rating: Double
    let thumbnailURL: URL?
}
