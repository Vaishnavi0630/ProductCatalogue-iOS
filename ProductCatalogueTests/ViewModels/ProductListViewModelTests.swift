//
//  ProductListViewModelTests.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//


import XCTest
@testable import ProductCatalogue

import XCTest
@testable import ProductCatalogue

@MainActor
final class ProductListViewModelTests: XCTestCase {

    private var mockRepository: MockProductRepository!
    private var sut: ProductListViewModel!

    override func setUp() async throws {
        try await super.setUp()

        let emptyResponse = ProductListResponse(
            products: [],
            total: 0,
            skip: 0,
            limit: 20
        )

        let emptyDetail = ProductDetail(
            id: 1,
            title: "Test Product",
            description: "Test description",
            price: 100,
            discountPercentage: 0,
            rating: 4.5,
            stock: 10,
            category: "beauty",
            brand: "Test Brand",
            thumbnailURL: nil,
            imageURLs: [],
            warrantyInformation: nil,
            shippingInformation: nil,
            availabilityStatus: nil,
            reviews: []
        )

        mockRepository = MockProductRepository(
            productsResults: [.success(emptyResponse)],
            productDetailResult: .success(emptyDetail)
        )

        sut = ProductListViewModel(
            repository: mockRepository
        )
    }

    // MARK: - Initial Loading Tests

    func testLoadProductsSuccessfully() async {
        // Arrange
        let product = Product(
            id: 1,
            title: "Test Product",
            price: 100,
            rating: 4.5,
            thumbnailURL: nil
        )

        let response = ProductListResponse(
            products: [product],
            total: 1,
            skip: 0,
            limit: 20
        )

        mockRepository = MockProductRepository(
            productsResults: [.success(response)],
            productDetailResult: .failure(.expectedFailure)
        )

        sut = ProductListViewModel(
            repository: mockRepository
        )

        // Act
        await sut.loadProducts()

        // Assert
        XCTAssertEqual(sut.products.count, 1)
        XCTAssertEqual(sut.products.first?.title, "Test Product")
        XCTAssertNil(sut.initialErrorMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockRepository.fetchProductsCallCount, 1)
    }

    func testLoadProductsFailure() async {
        // Arrange
        mockRepository = MockProductRepository(
            productsResults: [.failure(.expectedFailure)],
            productDetailResult: .failure(.expectedFailure)
        )

        sut = ProductListViewModel(
            repository: mockRepository
        )

        // Act
        await sut.loadProducts()

        // Assert
        XCTAssertTrue(sut.products.isEmpty)
        XCTAssertNotNil(sut.initialErrorMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockRepository.fetchProductsCallCount, 1)
    }

    // MARK: - Pagination Tests

    func testLoadMoreProductsAppendsProducts() async {
        // Arrange
        let firstProduct = Product(
            id: 1,
            title: "First Product",
            price: 100,
            rating: 4.5,
            thumbnailURL: nil
        )

        let secondProduct = Product(
            id: 2,
            title: "Second Product",
            price: 200,
            rating: 4.0,
            thumbnailURL: nil
        )

        let firstPage = ProductListResponse(
            products: [firstProduct],
            total: 2,
            skip: 0,
            limit: 1
        )

        let secondPage = ProductListResponse(
            products: [secondProduct],
            total: 2,
            skip: 1,
            limit: 1
        )

        mockRepository = MockProductRepository(
            productsResults: [
                .success(firstPage),
                .success(secondPage)
            ],
            productDetailResult: .failure(.expectedFailure)
        )

        sut = ProductListViewModel(
            repository: mockRepository
        )

        // Act
        await sut.loadProducts()
        await sut.loadMoreProducts()

        // Assert
        XCTAssertEqual(sut.products.count, 2)
        XCTAssertEqual(sut.products[0].title, "First Product")
        XCTAssertEqual(sut.products[1].title, "Second Product")
        XCTAssertNil(sut.paginationErrorMessage)
        XCTAssertFalse(sut.isLoadingMore)
        XCTAssertEqual(mockRepository.fetchProductsCallCount, 2)
    }
}
