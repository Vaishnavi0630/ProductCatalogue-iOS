//
//  ProductDetailViewModelTests.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import XCTest
@testable import ProductCatalogue

@MainActor
final class ProductDetailViewModelTests: XCTestCase {

    private var mockRepository: MockProductRepository!
    private var sut: ProductDetailViewModel!

    func testLoadProductSuccessfully() async {
        // Arrange
        let product = ProductDetail(
            id: 1,
            title: "Test Product",
            description: "Test description",
            price: 100,
            discountPercentage: 10,
            rating: 4.5,
            stock: 20,
            category: "beauty",
            brand: "Test Brand",
            thumbnailURL: nil,
            imageURLs: [],
            warrantyInformation: nil,
            shippingInformation: nil,
            availabilityStatus: "In Stock",
            reviews: []
        )

        mockRepository = MockProductRepository(
            productsResults: [
                .failure(.expectedFailure)
            ],
            productDetailResult: .success(product)
        )

        sut = ProductDetailViewModel(
            productID: 1,
            repository: mockRepository
        )

        // Act
        await sut.loadProduct()

        // Assert
        XCTAssertEqual(sut.product?.id, 1)
        XCTAssertEqual(sut.product?.title, "Test Product")
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockRepository.fetchProductCallCount, 1)
    }
    
    func testLoadProductFailure() async {
        // Arrange
        mockRepository = MockProductRepository(
            productsResults: [
                .failure(.expectedFailure)
            ],
            productDetailResult: .failure(.expectedFailure)
        )

        sut = ProductDetailViewModel(
            productID: 1,
            repository: mockRepository
        )

        // Act
        await sut.loadProduct()

        // Assert
        XCTAssertNil(sut.product)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockRepository.fetchProductCallCount, 1)
    }
}
