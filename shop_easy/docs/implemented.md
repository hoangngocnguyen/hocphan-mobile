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

## 5. Cập nhật hồ sơ người dùng từ DummyJSON

- **Mở rộng `User` model** (`lib/features/auth/models/user_model.dart`):
  - Bổ sung model `UserAddress` với các trường `address`, `city`, `state`, `postalCode`, `country`.
  - Bổ sung model `UserBank` với các trường `cardType`, `cardNumber`, `cardExpire`, `currency`.
  - `User.fromJson()` parse an toàn các trường `address` và `bank`, xử lý trường dữ liệu `id` dạng `int`, `num` hoặc `String`.
  - Không parse các trường không cần thiết như `crypto` và `company`.
  - Có helper `UserAddress.shortAddress` để tạo chuỗi địa chỉ ngắn và `UserBank.maskedCard` để che số thẻ.
  - Có các getter `isEmpty` để phân biệt dữ liệu người dùng chưa được cung cấp.

- **Cập nhật `ProfileHeaderCard`** (`lib/features/profile/widget/profile_header_card.dart`):
  - Trạng thái khách không tải avatar URL ngoài, hiển thị icon `Icons.person_outline_rounded` rõ ràng trong `CircleAvatar`.
  - Khách hàng hiển thị tiêu đề “Khách hàng”, lời nhắc đăng nhập và nút “Đăng nhập”.
  - Hàng thống kê “Bài viết”, “Người theo dõi”, “Đang theo dõi” chỉ hiển thị khi đã đăng nhập.
  - Người dùng đã đăng nhập hiển thị ảnh `user.image`, tên đầy đủ và email; avatar có `errorBuilder` fallback an toàn.

- **Cập nhật `ProfileScreen`** (`lib/features/profile/screens/profile_screen.dart`):
  - Trạng thái đăng nhập được xác định hoàn toàn bằng `context.watch<AuthProvider>().user != null`, không còn phụ thuộc dữ liệu giả hoặc tham số `isLoggedIn`.
  - Khi là khách: chỉ hiển thị `ProfileHeaderCard` với nút đăng nhập; ẩn đơn hàng, admin, địa chỉ, thanh toán, yêu thích và nút đăng xuất.
  - Khi đã đăng nhập: hiển thị đầy đủ các mục cá nhân; nút “Đơn hàng” điều hướng sang `OrderScreen`.
  - Mục “Dashboard Admin” chỉ hiển thị khi `user.isAdmin`, tức role của user là `admin`.
  - Nút giỏ hàng trên app bar chỉ hiển thị khi đã đăng nhập.

- **Chi tiết địa chỉ**:
  - Subtitle địa chỉ dùng `user.address?.shortAddress` và fallback “Chưa cập nhật địa chỉ” nếu không có dữ liệu.
  - Chạm vào mục địa chỉ mở `BottomSheet` hiển thị địa chỉ, thành phố, bang, mã bưu điện và quốc gia.
  - Nếu dữ liệu địa chỉ trống hoặc thiếu, BottomSheet hiển thị trạng thái “Chưa có địa chỉ”.

- **Chi tiết phương thức thanh toán**:
  - Subtitle thanh toán dùng `UserBank.maskedCard`, ví dụ “Mastercard •••• 7064”.
  - Chạm vào mục thanh toán mở `BottomSheet` hiển thị loại thẻ, số thẻ đã che toàn bộ trừ 4 số cuối, ngày hết hạn và loại tiền tệ.
  - Nếu dữ liệu thẻ trống hoặc thiếu, BottomSheet hiển thị trạng thái “Chưa có phương thức thanh toán”.

- **Luồng đăng xuất**:
  - Nút đăng xuất gọi `AuthProvider.logout()` để xóa Bearer token và đặt `user = null`.
  - Sau đăng xuất, ứng dụng điều hướng về `LoginScreen` và không còn hiển thị mục cá nhân giả hoặc menu quản trị.

- **Liên kết màn hình chính**:
  - `MainLayoutScreen` truyền `ProfileScreen()` mà không truyền trạng thái đăng nhập ngoài, đảm bảo `ProfileScreen` đồng bộ trực tiếp với `AuthProvider`.

- **Xác nhận kiểm tra**:
  - Các file model và giao diện hồ sơ đã được format bằng Dart formatter.
  - Không phát sinh lỗi phân tích trong `user_model.dart`, `profile_header_card.dart`, `profile_screen.dart` và `main_layout_screen.dart`.

## 6. Lọc sản phẩm theo danh mục trên trang chủ

- **Tích hợp danh mục DummyJSON**:
  - `ProductService.getCategories()` lấy danh sách slug từ `GET https://dummyjson.com/products/category-list`.
  - `ProductService.getProductsByCategory(String slug)` lấy sản phẩm từ `GET https://dummyjson.com/products/category/<slug>`.
  - Dữ liệu danh mục và sản phẩm được chuyển thành `List<String>` và `List<Product>` trong service; màn hình không đọc JSON trực tiếp.

- **Cập nhật `ProductProvider`**:
  - Bổ sung trạng thái `_searchKeyword` để Provider theo dõi đang ở chế độ tìm kiếm.
  - `selectCategory(String? slug)`:
    - `slug == null` chuyển về danh sách tất cả bằng `fetchProducts()`.
    - Có slug thì gọi API theo danh mục, đặt `_selectedCategory`, tắt phân trang và hiển thị trạng thái loading.
  - `search(String keyword)` đặt trạng thái tìm kiếm, xóa danh mục đang chọn và lấy kết quả bằng API `/products/search`.
  - `fetchProducts()` reset danh mục, từ khóa tìm kiếm và khôi phục phân trang.
  - `loadMore()` không thực thi khi đang lọc danh mục hoặc đang tìm kiếm.
  - `refresh()` giữ đúng chế độ hiện tại: làm mới danh mục đang chọn, kết quả tìm kiếm hoặc danh sách tất cả.

- **Cập nhật `HomeScreen`**:
  - Thêm hàng chip danh mục cuộn ngang ngay dưới thanh tìm kiếm.
  - Chip “Tất cả” đứng đầu; dữ liệu chip còn lại được tạo từ `ProductProvider.categories`.
  - Slug danh mục được đổi thành nhãn dễ đọc, ví dụ `mens-watches` → `Mens Watches`.
  - Chip đang chọn được tô màu chính của theme và đổi màu chữ sang trắng; chip khác dùng màu nền phụ.
  - Chạm danh mục xóa ô tìm kiếm và gọi `selectCategory(slug)`.
  - Chạm “Tất cả” gọi `selectCategory(null)` để tải lại danh sách phân trang.
  - Thêm nút xóa trong ô tìm kiếm để quay lại danh sách tất cả.

- **Đồng bộ trạng thái lọc**:
  - Chọn danh mục xóa từ khóa tìm kiếm để tránh hai bộ lọc hoạt động đồng thời.
  - Tìm kiếm xóa `selectedCategory`, đồng thời tắt tải thêm và phân trang.
  - Chip “Tất cả” chỉ được đánh dấu chọn khi không có danh mục và không có tìm kiếm đang hoạt động.

- **Trạng thái giao diện**:
  - Ưu tiên hiển thị loading khi đang gọi API.
  - Khi API lỗi và không có sản phẩm, hiển thị thông báo lỗi cùng nút “Thử lại”.
  - Nút thử lại gọi `refresh()` để làm mới đúng danh mục, tìm kiếm hoặc danh sách hiện tại.
  - Khi không có kết quả, hiển thị “Không tìm thấy sản phẩm phù hợp”.
  - Khi có dữ liệu, hiển thị `GridView`; Pull-to-refresh cũng làm mới đúng chế độ đang chọn.

- **Kiểm tra**:
  - Các file `product_provider.dart` và `home_screen.dart` đã được Dart formatter xử lý.
  - Không phát sinh lỗi phân tích trong hai file thay đổi chính.

## 7. Giỏ hàng theo người dùng với DummyJSON

- Thêm `CartItem` model để chuẩn hóa dữ liệu giỏ: id, title, price, quantity, discountPercentage và thumbnail.
- Thêm `CartService.getCartByUserId(int userId)` gọi `GET https://dummyjson.com/carts/user/{userId}`.
- Thêm `CartNotifier` quản lý giỏ trong RAM: tải dữ liệu API, thêm trùng sản phẩm cộng quantity, tăng/giảm/xóa/hoàn tác và tính tổng quantity/subtotal.
- Đăng ký `CartNotifier` trong `lib/main.dart` và tải giỏ sau khi đăng nhập thành công theo `AuthProvider.user.id`.
- Chưa đăng nhập khi thêm giỏ ở trang chủ hoặc chi tiết sản phẩm sẽ hiển thị SnackBar: “Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng”.
- Badge giỏ hàng trên trang chủ lấy tổng quantity từ `CartNotifier`, thay số lượng cố định trước đó.
- Viết lại `CartScreen` dùng `CartNotifier`: loading/error/empty state, danh sách API, tăng/giảm, xóa, hoàn tác và đồng bộ tổng tiền.
- Logout gọi `CartNotifier.clear()` để không giữ giỏ của người dùng cũ trong RAM.
- Các thay đổi sửa/xóa giỏ chỉ lưu trong phiên RAM vì DummyJSON không cung cấp mutation API cho cart trong phạm vi triển khai này.

## 8. Giao diện tối theo Material 3 (`AppTheme` & `ColorScheme`)

- Hoàn thiện `AppTheme.lightTheme` và `AppTheme.darkTheme` trong `lib/core/theme/app_theme.dart`.
- Dark theme sử dụng nền trung tính tối, không dùng xanh dương chói làm nền AppBar:
  - Background: `#121318`.
  - Surface: `#1C1F26`.
  - Surface container high: `#242832`.
  - Text chính: `#ECEEF4`.
  - Text phụ: `#B2B7C2`.
  - Primary tối tương phản: `#91B7F5`.
- Cấu hình thống nhất Material 3 cho AppBar, Card, NavigationBar, TabBar, Input, Button, Chip, Dialog, BottomSheet, Switch, Divider và ProgressIndicator.
- Thêm `AppSemanticColors` bằng `ThemeExtension` trong `lib/core/constants/app_colors.dart` cho các màu ngữ nghĩa như nền ảnh sản phẩm, placeholder và control surface.
- Các màn hình mua sắm, hồ sơ, xác thực, thông báo, chat, weather và admin đã ưu tiên đọc màu từ `ColorScheme` thay vì hardcode `Colors.white`, `Colors.black`, `AppColors.surface`, `AppColors.background`, `AppColors.textPrimary`, `AppColors.textSecondary` hoặc mã màu Light-only.
- Badge trạng thái đơn hàng, trạng thái thành công/cảnh báo/lỗi và snackbar được ánh xạ sang `primaryContainer`, `secondaryContainer`, `tertiaryContainer`, `errorContainer` cùng màu `on*` tương ứng để có độ tương phản tốt ở cả hai theme.
- `BottomNavigationBar/NavigationBar`, search, category chip, product card, product detail, cart summary và card hồ sơ đã được theme hóa động.
- `WeatherCard` giữ gradient xanh nhưng dùng tone xanh tối dịu trong Dark Mode để tránh độ chói.
- `ProductCart` có khung ảnh trung tính xung quanh ảnh, giúp sản phẩm tối như mascara/lipstick không chìm vào nền card tối.
- Hộp thoại xác nhận đăng xuất, bottom sheet chọn ngôn ngữ/cỡ chữ, profile detail sheet và notification card đều theo `surfaceContainer` và `outlineVariant` của theme hiện tại.

## 9. Danh sách sản phẩm yêu thích trong RAM

- Thêm `FavoriteNotifier` tại `lib/features/product/providers/favorite_notifier.dart`.
- `FavoriteNotifier` kế thừa `ChangeNotifier` và quản lý danh sách `List<Product>` trong RAM:
  - `favorites`: danh sách yêu thích không cho sửa trực tiếp từ ngoài.
  - `count`: số lượng sản phẩm yêu thích.
  - `isFavorite(productId)`: kiểm tra trạng thái yêu thích của sản phẩm.
  - `toggleFavorite(product)`: thêm hoặc bỏ sản phẩm và gọi `notifyListeners()`.
  - `removeFavorite(productId)`: bỏ một sản phẩm khỏi danh sách.
  - `clear()`: xóa danh sách khi đăng xuất.
- Đăng ký `FavoriteNotifier` app-wide trong `MultiProvider` của `lib/main.dart`.
- Cơ chế này đang lưu tạm trong RAM, không dùng `SharedPreferences`, nên dữ liệu yêu thích sẽ mất khi restart app.
- Khi đăng xuất:
  - `CartNotifier.clear()` xóa giỏ trong RAM.
  - `FavoriteNotifier.clear()` xóa danh sách yêu thích trong RAM.
- `HomeScreen` theo dõi `FavoriteNotifier` và truyền trạng thái `isFavorite` vào `ProductCart`.
- `ProductCart` hiển thị:
  - `Icons.favorite_border` khi chưa yêu thích.
  - `Icons.favorite_rounded` và màu `scheme.error` khi đã yêu thích.
- `ProductDetailScreen` theo dõi trạng thái yêu thích theo `product.id` và làm icon trái tim trên ảnh chuyển active tức thì.
- Tất cả luồng thêm/bỏ yêu thích đều gọi `FavoriteNotifier.toggleFavorite/removeFavorite`; không lưu trạng thái riêng lẻ trong từng Widget.
- Thêm `FavoriteProductsScreen` tại `lib/features/product/screens/favorite_products_screen.dart`:
  - Hiển thị danh sách yêu thích bằng `GridView` hai cột.
  - Hiển thị empty state khi chưa có sản phẩm.
  - Click thẻ hoặc ảnh mở `ProductDetailScreen`.
  - Click trái tim bỏ sản phẩm khỏi danh sách.
  - Click “Thêm vào giỏ” thêm sản phẩm với quantity mặc định `1` sau khi xác nhận đã đăng nhập.
- `ProfileScreen` theo dõi `FavoriteNotifier.count`, hiển thị subtitle dạng `N sản phẩm` và điều hướng tới `FavoriteProductsScreen`.
- `ProductDetailScreen` hỗ trợ chọn số lượng bằng nút `-`/`+`, giới hạn từ `1` đến `99`.
- “Thêm vào giỏ” và “Mua ngay” trong `ProductDetailScreen` dùng số lượng `_quantity` thay vì luôn cộng `1`.
- SnackBar liên quan yêu thích/mua hàng dùng màu theme động:
  - Thêm yêu thích: `primaryContainer` + `onPrimaryContainer`.
  - Bỏ yêu thích: `errorContainer` + `onErrorContainer`.
  - Thêm giỏ hàng/thành công: `tertiaryContainer` + `onTertiaryContainer` hoặc container phù hợp.
  - Yêu cầu đăng nhập/lỗi: `errorContainer` + `onErrorContainer`.

## Ghi chú cho agent tiếp theo

- Khi thêm màn hình mới, không hardcode nền trắng/xám/đen hoặc màu text tương ứng; lấy màu từ `Theme.of(context).colorScheme` và các `ThemeExtension` hiện có.
- Khi chỉnh màu semantic, ưu tiên cặp `container/onContainer` để giữ contrast ở cả Light và Dark Mode.
- Khi làm tính năng yêu thích mới, dùng `FavoriteNotifier` thay vì tạo `bool` hoặc `Set<int>` cục bộ trong từng màn hình.
- `FavoriteNotifier` hiện chỉ lưu RAM. Không mô tả feature này là persistent khi người dùng restart app hoặc chưa được implement `SharedPreferences` theo user ID.
