//
//  ProductRepositoryTests.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

@testable import ProductCatalogue
import XCTest

@MainActor
final class ProductRepositoryTests: XCTestCase {

    func testFetchProductsSuccessfully() async throws {
        // Arrange
        let invalidJSONString = """
        {
            "products": [
                {
                    "id": 1,
                    "title": "Test Product",
                    "price": 100,
                    "rating": 4.5,
                    "thumbnail": "https://example.com/image.jpg"
                }
            ],
            "total": 1,
            "skip": 0,
            "limit": 20
        }
        """
        let json = Data(invalidJSONString.utf8)
        let mockNetworkService = MockNetworkService()
        mockNetworkService.result = .success(json)
        let repository = ProductRepository(
            networkService: mockNetworkService
        )
        // Act
        let response = try await repository.fetchProducts(
            limit: 20,
            skip: 0
        )
        // Assert
        XCTAssertEqual(response.products.count, 1)
        XCTAssertEqual(response.products.first?.title, "Test Product")
        XCTAssertEqual(response.total, 1)
    }
    private func makeProductDetailJSON(reviewDate: String) -> Data {
        let json = """
        {
            "id": 1,
            "title": "Test Product",
            "description": "Test description",
            "price": 100,
            "discountPercentage": 10,
            "rating": 4.5,
            "stock": 20,
            "category": "beauty",
            "brand": "Test Brand",
            "thumbnail": "https://example.com/image.jpg",
            "images": [],
            "warrantyInformation": "1 year warranty",
            "shippingInformation": "Ships in 2 days",
            "availabilityStatus": "In Stock",
            "reviews": [
                {
                    "rating": 5,
                    "comment": "Excellent product",
                    "date": "\(reviewDate)",
                    "reviewerName": "John",
                    "reviewerEmail": "john@example.com"
                }
            ]
        }
        """
        return Data(json.utf8)
    }
// MARK: Test 1: Fractional seconds
    func testFetchProductWithFractionalDate() async throws {

        let dateString = "2026-12-24T10:30:45.123Z"

        let mockNetworkService = MockNetworkService()
        mockNetworkService.result = .success(
            makeProductDetailJSON(reviewDate: dateString)
        )

        let repository = ProductRepository(
            networkService: mockNetworkService
        )

        let product = try await repository.fetchProduct(id: 1)

        XCTAssertEqual(product.reviews.count, 1)
        XCTAssertEqual(product.reviews.first?.rating, 5)

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds
        ]

        XCTAssertEqual(
            product.reviews.first?.date,
            formatter.date(from: dateString)
        )
    }
 // MARK: Test 2: Standard ISO 8601 date
    func testFetchProductWithStandardDate() async throws {

        let dateString = "2026-12-24T10:30:45Z"

        let mockNetworkService = MockNetworkService()
        mockNetworkService.result = .success(
            makeProductDetailJSON(reviewDate: dateString)
        )

        let repository = ProductRepository(
            networkService: mockNetworkService
        )

        let product = try await repository.fetchProduct(id: 1)

        let formatter = ISO8601DateFormatter()

        XCTAssertEqual(
            product.reviews.first?.date,
            formatter.date(from: dateString)
        )
    }

    func testFetchProductSuccessfully() async throws {
        // Arrange
        let json = """
        {
            "id": 1,
            "title": "Test Product",
            "description": "Test description",
            "price": 100,
            "discountPercentage": 10,
            "rating": 4.5,
            "stock": 20,
            "category": "beauty",
            "brand": "Test Brand",
            "thumbnail": "https://example.com/image.jpg",
            "images": [
                "https://example.com/image.jpg"
            ],
            "warrantyInformation": "1 year warranty",
            "shippingInformation": "Ships in 2 days",
            "availabilityStatus": "In Stock",
            "reviews": []
        }
        """
        let invalidJSON = Data(json.utf8)

        let mockNetworkService = MockNetworkService()
        mockNetworkService.result = .success(invalidJSON)

        let repository = ProductRepository(
            networkService: mockNetworkService
        )

        // Act
        let product = try await repository.fetchProduct(id: 1)

        // Assert
        XCTAssertEqual(product.id, 1)
        XCTAssertEqual(product.title, "Test Product")
        XCTAssertEqual(product.description, "Test description")
        XCTAssertEqual(product.price, 100)
        XCTAssertEqual(product.brand, "Test Brand")
    }
    func testFetchProductsWithInvalidJSON() async {
        // Arrange
        let invalidJSONString = """
        {
            "products": [
                {
                    "id": 1,
                    "title": "Test Product"
                }
            ]
        }
        """

        let invalidJSON = Data(invalidJSONString.utf8)

        let mockNetworkService = MockNetworkService()
        mockNetworkService.result = .success(invalidJSON)

        let repository = ProductRepository(
            networkService: mockNetworkService
        )

        // Act & Assert
        do {
            _ = try await repository.fetchProducts(
                limit: 20,
                skip: 0
            )
            XCTFail("Expected decoding error, but request succeeded.")
        } catch {
            XCTAssertTrue(error is DecodingError)
        }
    }
}
