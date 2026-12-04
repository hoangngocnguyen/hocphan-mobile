# Những gì đã triển khai (Implemented)

Tài liệu này tổng hợp hiện trạng các phần đã hoàn thành trong dự án **ShopEasy** tính đến thời điểm hiện tại.

## 1. Cấu trúc & Thư viện (`pubspec.yaml`, `lib/main.dart`)
- **Thư viện đã cài đặt**: `dio`, `provider`, `shared_preferences`, `cached_network_image`, `go_router`, `sqflite`, `intl`.
- **Kiến trúc thư mục**: Tổ chức theo `feature-first` (`lib/core/`, `lib/features/<tên_feature>/` gồm `models/`, `services/`, `providers/`, `screens/`, `widgets/`).
- **State Management**: Đã cấu hình `MultiProvider` trong `lib/main.dart` với `ThemeController` và `ProductProvider`.

## 2. Core & Theme (`lib/core/`)
- `ThemeController` (`lib/core/theme/theme_controller.dart`): Quản lý chế độ sáng/tối, lưu trạng thái qua `SharedPreferences`.
- Constants & Theme: `app_colors.dart`, `app_sizes.dart`, `app_strings.dart`, `app_theme.dart`, `formatters.dart`.

## 3. Tính năng Sản phẩm (`lib/features/product/` & `lib/features/home/`)
- **Model `Product`** (`lib/features/product/models/product_model.dart`):
  - Có `fromJson`, `toJson` và getter `finalPrice` (`price * (1 - discountPercentage / 100)`).
  - Xử lý ép kiểu an toàn `(json['price'] as num).toDouble()`.
- **Service `ProductService`** (`lib/features/product/services/product_service.dart`):
  - Dùng `Dio` gọi `GET https://dummyjson.com/products?limit=...&skip=...` (`getProducts`).
  - Dùng `Dio` gọi `GET https://dummyjson.com/products/{id}` (`getProductById`).
- **Provider `ProductProvider`** (`lib/features/product/providers/product_provider.dart`):
  - Quản lý trạng thái `isLoading`, `isLoadingMore`, `hasMore`, `error`, `products`, `selectedProduct`.
  - Hỗ trợ `fetchProducts()`, `loadMore()` (phân trang), `fetchProductDetail(int id)`.
- **Màn hình `HomeScreen`** (`lib/features/home/screens/home_screen.dart`):
  - Đã kết nối `ProductProvider` để hiển thị danh sách sản phẩm thật từ DummyJSON và hỗ trợ tải thêm.

## 4. Các màn hình giao diện đã dựng (chưa nối API)
- Auth: `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`.
- Profile: `ProfileScreen` và các widget (`profile_header_card.dart`, `profile_menu_item.dart`, `quick_stat.dart`).
- Product Detail: `ProductDetailScreen` (chưa nối dữ liệu động từ API).
- Các màn hình khác: `SplashScreen`, `OnboardingScreen`, `MainLayoutScreen`, `CartScreen`, `OrderScreen`, `ChatScreen`, `NotificationsScreen`, `SettingsScreen`, `AdminDashboardScreen`, `WeatherScreen`.
