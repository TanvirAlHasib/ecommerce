# 🛍️ CraftyBay - Complete E-Commerce Flutter Application

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart)](https://dart.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2F%20Layered-teal)](#-architecture-overview)
[![State Management](https://img.shields.io/badge/State-Provider-blue)](#-state-management)
[![API](https://img.shields.io/badge/Backend-REST%20API-orange)](https://ecom-rs8e.onrender.com/api)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A production-grade, multi-platform mobile e-commerce application developed in **Flutter** following strict **Layered Architecture** principles. The application delivers a modern online shopping experience modeled after the CraftyBay design specifications, backed by a REST API.

---

## 📱 Application Screens & UI Flow

- **Splash Screen**: Centered brand mark, animated loader, and automated session/token routing.
- **Authentication Flow**:
  - **Login**: Email submission to initiate OTP verification or guest entry.
  - **OTP Verification**: 4-digit auto-advancing pin boxes with a 120s countdown timer and resend capability.
  - **Complete Profile**: First name, last name, mobile, city, and shipping address onboarding.
- **Main Shell**: Persistent bottom navigation bar controlling Home, Categories, Cart, and Wishlist.
- **Home Screen**:
  - Custom branding header with quick profile, support, and notification actions.
  - Real-time search bar.
  - Promotional carousel banner with auto-play and dot indicators.
  - All Categories horizontal selector with "See All".
  - Curated carousels for "Popular", "Special", and "New" products with direct wishlist toggling.
- **Category Browsing**:
  - Multi-column grid of product categories.
  - Category-filtered product grid with real-time API binding.
- **Product Details Screen**:
  - Image carousel slider with page indicators.
  - Quantity counter stepper (`- 01 +`).
  - Star ratings and clickable customer reviews link.
  - Interactive color and size variant pickers.
  - Scrollable product descriptions.
  - Bottom floating action bar with dynamic total calculation and "Add To Cart".
- **Product Reviews**:
  - User feedback cards with star ratings and reviewer names.
  - Floating action button leading to the **Create Review** form.
- **Shopping Cart**:
  - Item listing with product thumbnail, title, selected color/size, and unit price.
  - In-place quantity increment/decrement with live totals.
  - Item removal support.
  - Bottom checkout bar displaying total sum and one-tap checkout.
- **Wishlist**:
  - Saved favorites grid with quick remove or navigation to details.
- **Checkout & Order Processing**:
  - Detailed shipping address form.
  - Payment method selector: **Cash On Delivery (COD)** or **SSLCommerz (SSL)**.
  - Order price summary breakdown with confirmation dialog.

---

## 🏛️ Architecture Overview

The codebase is organized into four distinct layers to enforce separation of concerns, high testability, and clean maintainability:

```
lib/
├── app/                  # App layer: Routing, global theme, and design tokens
│   ├── app.dart
│   ├── app_routes.dart
│   └── constants/        # Colors, text styles, endpoints, dimensions
│
├── core/                 # Core layer: Cross-cutting utilities & infrastructure
│   ├── network/          # ApiClient, ApiResponse, typed exceptions
│   ├── storage/          # LocalStorage (SharedPreferences wrapper)
│   └── utils/            # AppSnackBar, input validators
│
├── data/                 # Data layer: Models & data repositories
│   ├── models/           # DTOs (User, Product, Category, Cart, Order, etc.)
│   └── repositories/     # Concrete REST API implementations
│
└── presentation/         # Presentation layer: UI & state management
    ├── state_holders/    # ChangeNotifier controllers (Auth, Cart, Home, etc.)
    ├── screens/          # Screen widgets grouped by feature domain
    └── widgets/          # Shared components (Buttons, Steppers, Cards, Logo)
```

---

## 🌐 API Integration Reference

All services connect to `https://ecom-rs8e.onrender.com/api`:

| Module | Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| **Auth** | `POST` | `/auth/login` | Email & password authentication |
| | `POST` | `/auth/signup` | Customer account registration |
| | `POST` | `/auth/verify-otp` | 4-digit code verification |
| | `POST` | `/auth/resend-otp` | Re-dispatch verification code |
| | `GET` | `/auth/profile` | Read user profile data |
| | `PATCH` | `/auth/profile` | Update profile and shipping address |
| **Categories** | `GET` | `/categories` | List all catalog categories |
| | `GET` | `/categories/:id` | Read category details by ID |
| **Products** | `GET` | `/products` | Query products (`count`, `page`, `tag`, `category`, `brand`) |
| | `GET` | `/products/id/:id`| Read single product by ID |
| | `GET` | `/products/:slug` | Read product by slug |
| **Sliders** | `GET` | `/slides` | Home promotional carousel banners |
| **Reviews** | `GET` | `/reviews?product=:id` | Fetch customer product reviews |
| | `POST` | `/review` | Create a new product review |
| **Cart** | `GET` | `/cart` | Fetch authenticated user's cart |
| | `POST` | `/cart` | Add product variant to cart |
| | `PATCH` | `/cart/:id` | Update item quantity |
| | `DELETE` | `/cart/:id` | Remove item from cart |
| **Wishlist** | `GET` | `/wishlist` | Fetch saved wishlist items |
| | `POST` | `/wishlist` | Add product to wishlist |
| | `DELETE` | `/wishlist/:id` | Remove product from wishlist |
| **Order** | `GET` | `/orders` | List user order history |
| | `POST` | `/order` | Place order with COD or SSL |
| | `PATCH` | `/orders/:id/cancel`| Cancel pending order |

---

## 🛠️ Tech Stack & Dependencies

- **Framework**: [Flutter](https://flutter.dev) (Dart 3.x)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **HTTP Client**: [http](https://pub.dev/packages/http)
- **Persistence**: [shared_preferences](https://pub.dev/packages/shared_preferences)
- **Formatting**: [intl](https://pub.dev/packages/intl)
- **Icons**: Cupertino Icons & Material Icons

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (v3.24.0 or later)
- Android Studio / VS Code with Flutter extension
- An active Android Emulator, iOS Simulator, or physical device

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/TanvirAlHasib/ecommerce.git
   cd ecommerce
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Verify analyzer checks (0 issues):**
   ```bash
   dart analyze
   ```

4. **Run architectural unit tests:**
   ```bash
   flutter test
   ```

5. **Run the application:**
   ```bash
   flutter run
   ```

---

## 🧪 Testing

Unit tests for data models, JSON serialization, and navigation controllers are located in `test/unit_test.dart`:

```bash
flutter test
```

Expected output:
```
00:00 +4: All tests passed!
```

---

## 📄 License

This project is licensed under the MIT License.
