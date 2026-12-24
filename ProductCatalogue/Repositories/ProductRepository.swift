//
//  ProductRepository.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 21/12/26.
//

import Foundation

enum ProductMappingError: Error, Equatable {
    case invalidDate(String)
}

final class ProductRepository: ProductRepositoryProtocol, Sendable {

    private let networkService: any NetworkServiceProtocol

    init(networkService: any NetworkServiceProtocol) {
        self.networkService = networkService
    }

    func fetchProducts(
        limit: Int,
        skip: Int
    ) async throws -> ProductListResponse {

        let response = try await networkService.request(
            .products(limit: limit, skip: skip),
            responseType: ProductListDTO.self
        )

        return ProductListResponse(
            products: response.products.map { $0.toDomain() },
            total: response.total,
            skip: response.skip,
            limit: response.limit
        )
    }

    func fetchProduct(
        id: Int
    ) async throws -> ProductDetail {

        let response = try await networkService.request(
            .product(id: id),
            responseType: ProductDetailDTO.self
        )

        return try response.toDomain()
    }
}

// MARK: - API Response DTOs

private struct ProductListDTO: Decodable, Sendable {

    let products: [ProductDTO]
    let total: Int
    let skip: Int
    let limit: Int
}

private struct ProductDTO: Decodable, Sendable {

    let id: Int
    let title: String
    let price: Double
    let rating: Double
    let thumbnail: String

    func toDomain() -> Product {
        Product(
            id: id,
            title: title,
            price: price,
            rating: rating,
            thumbnailURL: URL(string: thumbnail)
        )
    }
}

private struct ProductDetailDTO: Decodable, Sendable {

    let id: Int
    let title: String
    let description: String
    let price: Double
    let discountPercentage: Double
    let rating: Double
    let stock: Int
    let category: String
    let brand: String?
    let thumbnail: String
    let images: [String]
    let warrantyInformation: String?
    let shippingInformation: String?
    let availabilityStatus: String?
    let reviews: [ProductReviewDTO]

    func toDomain() throws -> ProductDetail {
        ProductDetail(
            id: id,
            title: title,
            description: description,
            price: price,
            discountPercentage: discountPercentage,
            rating: rating,
            stock: stock,
            category: category,
            brand: brand,
            thumbnailURL: URL(string: thumbnail),
            imageURLs: images.compactMap { URL(string: $0) },
            warrantyInformation: warrantyInformation,
            shippingInformation: shippingInformation,
            availabilityStatus: availabilityStatus,
            reviews: try reviews.map { try $0.toDomain() }
        )
    }
}

private struct ProductReviewDTO: Decodable, Sendable {

    let rating: Int
    let comment: String
    let date: String
    let reviewerName: String
    let reviewerEmail: String

    func toDomain() throws -> ProductReview {

        let fractionalFormatter = ISO8601DateFormatter()
        fractionalFormatter.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds
        ]

        let standardFormatter = ISO8601DateFormatter()
        standardFormatter.formatOptions = [
            .withInternetDateTime
        ]

        guard let reviewDate = fractionalFormatter.date(from: date)
            ?? standardFormatter.date(from: date) else {
            throw ProductMappingError.invalidDate(date)
        }

        return ProductReview(
            rating: rating,
            comment: comment,
            date: reviewDate,
            reviewerName: reviewerName,
            reviewerEmail: reviewerEmail
        )
    }
}
