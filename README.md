# Product Catalogue – iOS Application

A SwiftUI-based Product Catalogue application that allows users to browse products, navigate to product details, view product images and read customer reviews.

The application integrates with the DummyJSON Products API and implements pagination, asynchronous networking, error handling and unit testing.

---

## 1. Project Overview

The application consists of two main screens:

### Product Listing Screen
- Fetches products from the Product Listing API.
- Displays product thumbnail, title, price and rating.
- Supports infinite scrolling with pagination.
- Displays a footer loading indicator while fetching the next page.
- Provides retry functionality if pagination fails.
- Prevents duplicate pagination requests.

### Product Details Screen
- Receives the selected product ID from the listing screen.
- Fetches product details independently using the Product Detail API.
- Displays product title, price, rating and description.
- Displays available product images in an image carousel.
- Displays customer reviews, including reviewer name, rating and comment.
- Handles loading, content, empty and error states.
- Provides retry functionality.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Swift | Programming language |
| SwiftUI | UI development |
| MVVM | Application architecture |
| Repository Pattern | Data access abstraction |
| URLSession | Network communication |
| Codable | JSON serialization and deserialization |
| Swift Concurrency | Asynchronous operations |
| XCTest | Unit testing |
| Protocols | Abstraction and dependency injection |
| SwiftLint | Code quality and style enforcement |
| Git | Version control |

## 3. Prerequisites

- macOS
- Xcode
- Swift
- iOS Simulator or physical iOS device
- Git

The project uses SwiftUI and does not require third-party dependency installation based on the current project structure.

## 4. Setup Instructions

### Step 1: Clone the repository

git clone https://github.com/Vaishnavi0630/ProductCatalogue-iOS.git

### Step 2: Navigate to the project directory

cd ProductCatalogue

### Step 3: Open the project

Open `ProductCatalogue.xcodeproj` in Xcode.

### Step 4: Select the build target

Select the ProductCatalogue scheme and choose an iOS Simulator or physical device.

### Step 5: Build and run

Build the application:

Cmd + B

Run the application:

Cmd + R

No API key, authentication token or additional environment configuration is required.

## 5. API Integration

The application uses the public DummyJSON Products API.

**Base URL**

https://dummyjson.com

API Documentation:

https://dummyjson.com/docs/products

### 5.1 Product Listing API

**Method:** GET

**Endpoint:**

/products?limit=20&skip=0

**Complete URL:**

https://dummyjson.com/products?limit=20&skip=0

**Query Parameters**

| Parameter | Description | Example |
|---|---|---|
| limit | Number of products to fetch | 20 |
| skip | Number of products to skip | 0 |

**Pagination Example**

First page:

/products?limit=20&skip=0

Second page:

/products?limit=20&skip=20

Third page:

/products?limit=20&skip=40

The listing screen loads additional products as the user approaches the end of the list.

The pagination implementation prevents duplicate requests and stops fetching when no additional products are available.

### 5.2 Product Details API

**Method:** GET

**Endpoint:**

/products/{id}

**Example:**

https://dummyjson.com/products/1

The listing screen passes only the product ID during navigation.

The detail screen uses this ID to make a separate API request and retrieve complete product information.

### 5.3 Loading State Simulation

DummyJSON supports a delay query parameter.

Example:

https://dummyjson.com/products?limit=20&skip=0&delay=2000

This introduces an approximately two-second delay to demonstrate loading indicators and asynchronous UI states.

## 6. Architecture Overview

The application follows the MVVM architecture with a Repository pattern.

The architecture separates UI presentation, application logic and networking responsibilities.

### Architecture Components

**View Layer**
- ProductListView
- ProductRowView
- ProductDetailView

Responsible for displaying UI and handling user interactions.

**ViewModel Layer**
- ProductListViewModel
- ProductDetailViewModel

Responsible for managing presentation logic, API operations, pagination and UI states.

**Model Layer**
- Product
- ProductDetail
- ProductListResponse
- ProductReview

Responsible for representing product data and API response information.

**Networking Layer**
- APIEndPoint
- NetworkError
- NetworkService
- NetworkServiceProtocol

Responsible for API endpoint configuration, network requests, response handling and error management.

**Repository Layer**
- ProductRepository
- ProductRepositoryProtocol

Responsible for abstracting data access and providing product information to the application.

### Application Data Flow

#### Product Listing

ProductListView
      |
      v
ProductListViewModel
      |
      v
ProductRepositoryProtocol
      |
      v
ProductRepository
      |
      v
NetworkService
      |
      v
DummyJSON API

#### Product Details

ProductListView
      |
      | Pass Product ID
      v
ProductDetailView
      |
      v
ProductDetailViewModel
      |
      v
ProductRepositoryProtocol
      |
      v
ProductRepository
      |
      v
NetworkService
      |
      v
DummyJSON API

## 7. Project Folder Structure

The project is organized into separate folders based on responsibilities.

ProductCatalogue/
│
├── App/
│   ├── AppContainer.swift
│   └── ProductCatalogueApp.swift
│
├── Model/
│   ├── Product.swift
│   ├── ProductDetail.swift
│   ├── ProductListResponse.swift
│   └── ProductReview.swift
│
├── Networking/
│   ├── APIEndPoint.swift
│   ├── NetworkError.swift
│   ├── NetworkService.swift
│   └── NetworkServiceProtocol.swift
│
├── Repositories/
│   ├── ProductRepository.swift
│   └── ProductRepositoryProtocol.swift
│
├── View/
│   ├── Common/
│   │
│   ├── ProductDetail/
│   │   └── ProductDetailView.swift
│   │
│   └── ProductList/
│       ├── ProductListView.swift
│       └── ProductRowView.swift
│
├── ViewModels/
│   ├── ProductDetailViewModel.swift
│   └── ProductListViewModel.swift
│
├── Assets/
│
├── ContentView.swift
│
└── ProductCatalogueTests/
    ├── Mocks/
    │   └── MockProductRepository.swift
    │
    └── ProductRepositoryTests.swift

## 8. Key Implementation Decisions

### 8.1 MVVM Architecture

MVVM separates UI presentation from application logic.

- Views are responsible for displaying information.
- ViewModels manage presentation logic and UI state.
- Models represent application data.

This improves separation of concerns and makes the application easier to maintain and test.

### 8.2 Repository Pattern

The repository pattern abstracts data access from ViewModels.

`ProductRepositoryProtocol` defines the repository contract, while `ProductRepository` provides its implementation.

This allows mock repositories to be injected during testing without depending on actual network calls.

### 8.3 Protocol-Oriented Networking

The networking layer uses protocols to abstract network operations.

`NetworkServiceProtocol` provides an abstraction for networking, allowing implementations to be replaced or mocked when required.

### 8.4 URLSession

URLSession is used for HTTP communication.

A reusable networking service handles requests and response processing rather than implementing networking separately inside each ViewModel.

### 8.5 Codable

Codable is used to decode JSON API responses into Swift model objects.

Separate models represent product listing responses, product details and customer reviews.

### 8.6 Swift Concurrency

Swift Structured Concurrency is used for asynchronous operations.

The async/await approach makes networking code easier to read and maintain while avoiding blocking the main thread.

### 8.7 Pagination

Pagination uses the `limit` and `skip` parameters.

The implementation handles:
- Initial product loading.
- Loading additional products.
- Preventing duplicate page requests.
- Footer loading indicators.
- Retry after pagination failure.
- Stopping requests when all products are loaded.

### 8.8 Navigation

The application passes only the selected product ID from the listing screen to the detail screen.

The detail screen independently fetches product information instead of depending on the complete product object from the listing screen.

### 8.9 Dependency Injection

Repository dependencies are abstracted through protocols.

This allows production and mock implementations to be used independently, improving testability and reducing tight coupling.

### 8.10 SwiftLint

SwiftLint is configured to maintain consistent Swift coding standards and improve code quality.

Configuration is maintained in:

.swiftlint.yml

## 9. Error Handling and UI States

The application handles different UI and networking states.

| State | Description |
|---|---|
| Loading | Displays a loading indicator during API requests |
| Content | Displays successfully fetched data |
| Empty | Handles empty product or review responses |
| Error | Displays an appropriate error state |
| Retry | Allows users to retry failed requests |

The networking layer also handles errors such as network failures, invalid responses and JSON decoding failures.

## 10. Unit Testing

The project uses XCTest for unit testing.

A mock repository is maintained separately from the production repository implementation.

**Mock Implementation:**

ProductCatalogueTests/
    Mocks/
        MockProductRepository.swift

The mock repository allows ViewModels and repository-related functionality to be tested without making actual API calls.

### Tests visible in the project

- `ProductRepositoryTests`
  - `testFetchProductsSuccessfully()`

- `ProductDetailViewModelTests`
  - `testLoadProductSuccessfully()`

The Xcode test report shows successful execution of the displayed tests.

### Running Tests

Open the project in Xcode and execute:

Cmd + U

## 11. Git Repository and Commit History

Git is used for source control and tracking implementation changes.

**Repository:** ProductCatalogue

**GitHub username shown:** Vaishnavi0630

**Visible latest commit:**

4580ebf
test: add unit tests for product catalogue

**Total commits shown in GitHub:** 14

### Important Visible Commits

| Commit message | Purpose |
|---|---|
| Initial commit | Initial project and README setup |
| chore: add gitignore for Xcode project | Added Git ignore configuration |
| chore: configure SwiftLint | Configured SwiftLint |
| test: add API response delay for loading states | Added API response delay for testing loading behaviour |
| test: add unit tests for product catalogue | Added unit tests |

The repository also contains:

- ProductCatalogue.xcodeproj
- ProductCatalogue source folder
- ProductCatalogueTests
- .gitignore
- .swiftlint.yml
- README.md

### View Git History

To view all commits:

git log --oneline

To view commit history with dates and authors:

git log --pretty=format:"%h | %ad | %an | %s" --date=short

To view the latest commit:

git log -1

**Note:** The repository currently displays 14 commits. The commit messages listed above are those visible in the supplied repository screenshot; they are not intended to represent the complete commit history.

## 12. Future Improvements

Potential improvements include:

- Implement product search and filtering.
- Add local caching for product data.
- Introduce offline support.
- Add image caching and optimization.
- Improve accessibility.
- Expand unit test coverage.
- Add UI automation tests.

## 13. Assignment Requirements Coverage

| Requirement | Implementation |
|---|---|
| SwiftUI application | SwiftUI |
| Product listing | ProductListView |
| Product details | ProductDetailView |
| Pagination | Limit and skip |
| Infinite scrolling | ProductListViewModel |
| Separate detail API request | Product ID-based navigation |
| Image carousel | Product images |
| Customer reviews | ProductReview |
| Reusable networking | NetworkService |
| Architecture | MVVM + Repository |
| Swift concurrency | async/await |
| Dependency injection | Protocol-based abstraction |
| Unit testing | XCTest and mock repository |
| Code quality | SwiftLint |
| Documentation | README.md |

---

**API Documentation:** https://dummyjson.com/docs/products

**Application:** Product Catalogue

**Platform:** iOS

**Language:** Swift

**UI Framework:** SwiftUI
