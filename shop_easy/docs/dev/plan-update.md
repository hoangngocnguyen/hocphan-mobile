(đã triển)
# Kế hoạch triển khai tiếp (API Integration Plan)

Kế hoạch này đối chiếu yêu cầu trong tài liệu thực hành (DummyJSON, Dio, Bearer token, Provider) với cấu trúc `feature-first` hiện có của dự án. Không thay đổi cấu trúc thư mục hiện tại, chỉ bổ sung các phần còn thiếu.

---

## 1. Chuẩn hóa Core Network & Xử lý lỗi (`lib/core/network/`)
Hiện tại `ProductService` đang tự khởi tạo `Dio` riêng lẻ và `ProductProvider` đang hiển thị lỗi thô (`$e`). Cần tách `Dio` dùng chung để gắn Bearer token một lần cho toàn ứng dụng.

- **Tạo `ApiClient` (`lib/core/network/api_client.dart`)**:
  - Khởi tạo một instance `Dio` duy nhất với `BaseOptions(baseUrl: 'https://dummyjson.com')`.
  - Cung cấp helper `setAuthToken(String token)` (`dio.options.headers['Authorization'] = 'Bearer $token'`) và `clearAuthToken()` (`dio.options.headers.remove('Authorization')`).
  - (Tùy chọn debug) Có thể gắn `LogInterceptor` khi cần kiểm tra header.
- **Tạo hàm chuẩn hóa lỗi (`lib/core/network/api_error.dart`)**:
  - Hàm `errorMessage(Object e)` bắt `DioException`:
    - `statusCode == null` -> `'Không kết nối được máy chủ. Kiểm tra mạng và thử lại.'`
    - `400` -> `'Tên đăng nhập hoặc mật khẩu không đúng.'`
    - `401` -> `'Phiên đăng nhập đã hết hạn.'`
    - `404` -> `'Không tìm thấy dữ liệu.'`
    - Mặc định -> `'Đã có lỗi xảy ra. Vui lòng thử lại.'`
- **Cập nhật `ProductService` & `ProductProvider`**:
  - `ProductService` dùng `ApiClient.dio` thay vì `Dio()` riêng.
  - `ProductProvider` dùng `errorMessage(e)` thay cho `'...: $e'`.

---

## 2. Tính năng Đăng nhập & Bearer Token (`lib/features/auth/`)
- **Model `User`** (`lib/features/auth/models/user_model.dart`):
  - Các trường: `id`, `username`, `firstName`, `lastName`, `email`, `image`.
  - `factory User.fromJson(Map<String, dynamic> json)` dùng chung cho cả `POST /auth/login` và `GET /auth/me` (không lưu `accessToken` vào `User`).
- **Service `AuthService`** (`lib/features/auth/services/auth_service.dart`):
  - `login(String username, String password)`: gọi `POST /auth/login`, lấy `accessToken`, gọi `ApiClient.setAuthToken(token)`, trả về `User`.
  - `getMe()`: gọi `GET /auth/me` (tự động kèm header `Authorization` từ `ApiClient`), trả về `User`.
  - `logout()`: gọi `ApiClient.clearAuthToken()`.
- **Provider `AuthProvider`** (`lib/features/auth/providers/auth_provider.dart`):
  - Trạng thái: `User? user`, `bool isLoading`, `String? error`.
  - `Future<bool> login(String username, String password)`: bật `isLoading`, gọi `AuthService.login`, bắt lỗi qua `errorMessage(e)`, trả về `user != null`.
  - `void logout()`: gọi `AuthService.logout()`, đặt `user = null`, `notifyListeners()`.
  - Đăng ký `AuthProvider` vào `MultiProvider` trong `lib/main.dart`.
- **Nối giao diện `LoginScreen`** (`lib/features/auth/screens/login_screen.dart`):
  - Dùng `context.watch<AuthProvider>()` để hiển thị `auth.error` (màu đỏ) và trạng thái loading trên nút Đăng nhập (`onPressed: auth.isLoading ? null : _onLogin`).
  - Dùng `context.read<AuthProvider>().login(...)`, nếu thành công và `mounted` thì điều hướng sang màn hình chính (`pushReplacement`).

---

## 3. Màn hình Tài khoản (`lib/features/profile/`)
- **Nối giao diện `ProfileScreen`** (`lib/features/profile/screens/profile_screen.dart`):
  - Dùng `context.watch<AuthProvider>().user` để hiển thị tên (`${user.firstName} ${user.lastName}`), `user.email`, ảnh đại diện (`NetworkImage(user.image)` hoặc `CachedNetworkImage`).
  - Nếu `user == null`: hiển thị trạng thái chưa đăng nhập.
  - Nút Đăng xuất: gọi `context.read<AuthProvider>().logout()` và điều hướng về `LoginScreen` (`pushReplacement`).

---

## 4. Hoàn thiện Product: Tìm kiếm, Lọc danh mục & Chi tiết
- **Tìm kiếm & Lọc danh mục (`ProductService` & `ProductProvider`)**:
  - `ProductService`:
    - `searchProducts(String keyword)` -> `GET /products/search?q=...`
    - `getCategories()` -> `GET /products/category-list` (trả về `List<String>`)
    - `getProductsByCategory(String slug)` -> `GET /products/category/$slug`
  - `ProductProvider`:
    - Thêm `categories`, `selectedCategory`, `search(String keyword)`, `selectCategory(String? slug)`.
  - **`HomeScreen`**:
    - Ô tìm kiếm: `onSubmitted` gọi `context.read<ProductProvider>().search(text)`.
    - Kéo để làm mới (`RefreshIndicator`): gọi `fetchProducts()`.
    - Hàng chip danh mục: đọc `categories` bằng `watch`, chạm chip gọi `selectCategory(slug)` bằng `read`; chip "Tất cả" gọi `fetchProducts()`.
    - Đảm bảo thứ tự kiểm tra UI: `isLoading` -> `error != null` (kèm nút "Thử lại") -> `products.isEmpty` ("Không tìm thấy sản phẩm") -> `GridView`.
- **Chi tiết sản phẩm (`ProductDetailScreen`)**:
  - Chỉ truyền `id` khi mở từ thẻ sản phẩm (`ProductCart`).
  - Dùng `StatefulWidget` + `setState` (hoặc `ProductService.getProductById(widget.id)` trong `initState`), kiểm tra `if (!mounted) return;` trước `setState`.
  - Hiển thị đủ 3 trạng thái: Đang tải, Lỗi (kèm nút Thử lại), Có dữ liệu.

---

## 5. Kiểm tra & Tiêu chí hoàn thành
- Kiểm tra `android/app/src/main/AndroidManifest.xml` đã có quyền `android.permission.INTERNET`.
- Đảm bảo các file trong `screens/` không `import 'package:dio/dio.dart'` và không đọc trực tiếp `json['...']`.
- Kiểm thử luồng đăng nhập (`emilys` / `emilyspass`), sai mật khẩu (hiện lỗi tiếng Việt), xem hồ sơ, đăng xuất, và kiểm chứng Bearer token với `GET /auth/me`.
