//
//  ProductDetail.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

import Foundation

struct ProductDetail: Equatable, Sendable {

    let id: Int
    let title: String
    let description: String
    let price: Double
    let discountPercentage: Double
    let rating: Double
    let stock: Int
    let category: String
    let brand: String?
    let thumbnailURL: URL?
    let imageURLs: [URL]
    let warrantyInformation: String?
    let shippingInformation: String?
    let availabilityStatus: String?
    let reviews: [ProductReview]
}
