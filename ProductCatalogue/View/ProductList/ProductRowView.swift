//
//  Untitled.swift
//  ProductCatalogue
//
//  Created by vaishnavi sasane on 22/12/26.
//

import SwiftUI

struct ProductRowView: View {

    let product: Product

    var body: some View {
        HStack(spacing: 12) {

            // Product Image
            AsyncImage(url: product.thumbnailURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                case .failure:
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)

                case .empty:
                    ProgressView()

                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 90, height: 90)
            .background(Color.gray.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            // Product Information
            VStack(alignment: .leading, spacing: 8) {

                Text(product.title)
                    .font(.headline)
                    .lineLimit(2)

                Text(product.price, format: .currency(code: "USD"))
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Label(
                    String(format: "%.1f", product.rating),
                    systemImage: "star.fill"
                )
                .font(.caption)
                .foregroundStyle(.orange)
            }

            Spacer()
        }
        .padding(.vertical, 6)
    }
}
