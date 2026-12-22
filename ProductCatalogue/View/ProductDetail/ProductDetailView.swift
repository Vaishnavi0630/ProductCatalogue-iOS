import SwiftUI

struct ProductDetailView: View {

    // MARK: - Dependencies

    @State private var viewModel: ProductDetailViewModel

    // MARK: - Initialization

    init(
        productID: Int,
        repository: any ProductRepositoryProtocol
    ) {
        _viewModel = State(
            initialValue: ProductDetailViewModel(
                productID: productID,
                repository: repository
            )
        )
    }

    // MARK: - View

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.product == nil {
                ProgressView("Loading product...")
            } else if let product = viewModel.product {
                detailContent(product)
            } else {
                errorView
            }
        }
        .navigationTitle("Product Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadProduct()
        }
    }

    // MARK: - Content

    private func detailContent(_ product: ProductDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                imageGallery(for: product)

                VStack(alignment: .leading, spacing: 8) {
                    Text(product.title)
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(product.price, format: .currency(code: "USD"))
                        .font(.title3)
                        .fontWeight(.semibold)

                    Label(
                        String(format: "%.1f", product.rating),
                        systemImage: "star.fill"
                    )
                    .foregroundStyle(.orange)
                }

                Divider()

                Text(product.description)
                    .font(.body)

                productInformation(product)

                if !product.reviews.isEmpty {
                    reviewsSection(product.reviews)
                }
            }
            .padding()
        }
    }

    // MARK: - Image Gallery

    private func imageGallery(for product: ProductDetail) -> some View {
        let imageURLs = product.imageURLs.isEmpty
            ? product.thumbnailURL.map { [$0] } ?? []
            : product.imageURLs

        return Group {
            if imageURLs.isEmpty {
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                    .background(Color.gray.opacity(0.1))
            } else {
                TabView {
                    ForEach(Array(imageURLs.enumerated()), id: \.offset) { item in
                        AsyncImage(url: item.element) { phase in
                            // Image phase handling here.
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()

                            case .failure:
                                Image(systemName: "photo")
                                    .foregroundStyle(.secondary)

                            case .empty:
                                ProgressView()

                            @unknown default:
                                EmptyView()
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 260)
                    }
                }
                .tabViewStyle(.page)
                .frame(height: 260)
            }
        }
    }

    // MARK: - Product Information

    private func productInformation(
        _ product: ProductDetail
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Product Information")
                .font(.headline)

            informationRow("Category", value: product.category)
            informationRow("Brand", value: product.brand ?? "N/A")
            informationRow("Stock", value: "\(product.stock)")
            informationRow(
                "Availability",
                value: product.availabilityStatus ?? "N/A"
            )
            informationRow(
                "Warranty",
                value: product.warrantyInformation ?? "N/A"
            )
            informationRow(
                "Shipping",
                value: product.shippingInformation ?? "N/A"
            )
        }
    }

    private func informationRow(
        _ title: String,
        value: String
    ) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }

    // MARK: - Reviews

    private func reviewsSection(
        _ reviews: [ProductReview]
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Customer Reviews")
                .font(.headline)

            ForEach(Array(reviews.enumerated()), id: \.offset) { item in
                let review = item.element
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(review.reviewerName)
                            .fontWeight(.semibold)

                        Spacer()

                        Label(
                            "\(review.rating)",
                            systemImage: "star.fill"
                        )
                        .foregroundStyle(.orange)
                    }

                    Text(review.comment)
                        .font(.subheadline)

                    Text(
                        review.date.formatted(
                            date: .abbreviated,
                            time: .omitted
                        )
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Divider()
            }
        }
    }

    // MARK: - Error State

    private var errorView: some View {
        VStack(spacing: 12) {
            Text(
                viewModel.errorMessage
                    ?? "Unable to load product details."
            )
            .multilineTextAlignment(.center)

            Button("Retry") {
                Task {
                    await viewModel.retryLoading()
                }
            }
        }
        .padding()
    }
}
