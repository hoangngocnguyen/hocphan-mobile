# Kế hoạch triển khai: Switch border và Nhớ đăng nhập

## Mục tiêu

1. Sửa switch ở trạng thái tắt để luôn có border rõ ràng, không bị hòa/đồng nền.
2. Triển khai chức năng “Nhớ đăng nhập” thật sự: duy trì phiên đăng nhập khi đóng và mở lại app.
3. Giữ phiên làm việc nhất quán giữa màn hình đăng nhập, cài đặt, splash và lúc đăng xuất.

## 1. Sửa border của switch

### Vị trí thay đổi

- `lib/core/theme/app_theme.dart`
- Nếu cần can thiệp trực tiếp: `lib/features/settings/screens/settings_screen.dart`

### Cấu hình theme

Trong `SwitchThemeData` của cả `lightTheme` và `darkTheme`, cấu hình:

- `thumbColor`: màu thumb khác nhau rõ giữa trạng thái bật và tắt.
- `trackColor`: màu nền khác nhau giữa trạng thái bật và tắt.
- `trackOutlineColor`: không để `Colors.transparent` khi switch đang tắt.

Quy tắc đề xuất:

- Đang tắt:
  - track: `scheme.surfaceContainerHighest`
  - thumb: `scheme.onSurfaceVariant`
  - border: `scheme.outline` hoặc `scheme.outlineVariant`, tùy độ tương phản
- Đang bật:
  - track: `scheme.primary`
  - thumb: `scheme.onPrimary`
  - border: transparent

Không dùng `Scheme.surface` làm màu thumb tắt trong theme tối vì sẽ bị mất hình trên track tối. Ưu tiên dùng token của `ColorScheme` thay cho `Colors.grey` hoặc `AppColors` hardcode.

### Kiểm tra

- Light mode: trạng thái tắt có border rõ.
- Dark mode: trạng thái tắt có border và thumb vẫn phân biệt track.
- Tất cả `SwitchListTile` dùng chung cấu hình theme, không chỉ màn hình settings.
- Kiểm tra switch của “Nhận thông báo”, “Chế độ tối” và “Nhớ đăng nhập”.

## 2. Thiết kế lưu trạng thái nhớ đăng nhập

### Nguyên tắc bảo mật

Không lưu mật khẩu người dùng vào `SharedPreferences`.

Có hai lớp dữ liệu:

- `SharedPreferences`: lưu tùy chọn nhẹ và không nhạy cảm
  - key `remember_login_enabled`
  - trạng thái bật/tắt
  - tùy chọn lưu username để tiện điền form
- `flutter_secure_storage` hoặc cơ chế secure storage tương đương: lưu access token khi tùy chọn được bật

Nếu dự án chưa muốn thêm secure storage ngay, có thể lưu access token tạm thời trong `SharedPreferences` chỉ ở giai đoạn MVP, nhưng đây không phải phương án an toàn cho production. Kế hoạch chuẩn nên thêm `flutter_secure_storage`.

### Các key đề xuất

- `remember_login_enabled`: bool
- `saved_username`: String (chỉ lưu nếu người dùng bật nhớ đăng nhập)
- secure storage key `auth_access_token`: String

Có thể lưu refresh token nếu backend cung cấp, nhưng hiện tại API service chỉ nhận `accessToken` nên không nên giả định refresh token tồn tại.

## 3. Tạo lớp quản lý phiên đăng nhập

Nên đưa persistence ra khỏi UI và đưa vào `AuthProvider` hoặc một `AuthSessionController` riêng.

### Các API nên có

- `isRememberLoginEnabled`
- `setRememberLoginEnabled(bool value)`
- `restoreSession()`
- `login(username, password, {required bool rememberLogin})`
- `logout()`

Luồng login:

1. Gọi API login như hiện tại.
2. API trả access token.
3. Gắn token vào `ApiClient` để dùng cho `/auth/me` và các API cần xác thực.
4. Nếu `_rememberLoginEnabled == true`:
   - lưu `remember_login_enabled = true`
   - lưu username vào `SharedPreferences`
   - lưu access token vào secure storage
5. Nếu không bật:
   - xóa username đã lưu
   - xóa token khỏi secure storage
   - lưu `remember_login_enabled = false`

Lưu ý: luôn lưu tùy chọn sau khi đăng nhập thành công. Không lưu tùy chọn hoặc token khi login thất bại.

### Khôi phục session khi app mở

Tại `main.dart` hoặc `SplashScreen`:

1. Khởi tạo `SharedPreferences`.
2. Tạo `AuthProvider` với shared preferences và secure-storage adapter nếu kiến trúc cho phép.
3. Gọi `restoreSession()` trong splash.
4. Đọc `remember_login_enabled`.
5. Nếu false: không khôi phục phiên, chuyển về màn hình chính ở trạng thái chưa đăng nhập.
6. Nếu true:
   - đọc access token trong secure storage
   - gọi `ApiClient.setAuthToken(token)`
   - gọi `/auth/me` để lấy lại thông tin user mới nhất
   - nếu thành công: `isAuthenticated = true`, chuyển trang chủ ở trạng thái đã đăng nhập
   - nếu token hết hạn hoặc restore thất bại: xóa token, đặt về chưa đăng nhập, chuyển trang chủ hoặc login nếu luồng yêu cầu đăng nhập

Màn hình splash hiện đang luôn chuyển `isLoggedIn: false` sau onboarding. Luồng này cần được cập nhật để dùng kết quả từ `AuthProvider.restoreSession()` thay vì mặc định false.

## 4. Cập nhật màn hình đăng nhập

Nếu `Nhớ đăng nhập` chỉ tồn tại ở settings thì người dùng chưa thể quyết định tại lúc login.

Kế hoạch UI đề xuất:

- Thêm một `Checkbox` hoặc `Switch` “Nhớ đăng nhập” ngay dưới ô mật khẩu hoặc trong nhóm action login.
- Giá trị ban đầu đọc từ `AuthProvider.isRememberLoginEnabled`.
- Khi mở lại app, đọc `saved_username` để điền sẵn username (không điền mật khẩu).
- Khi người dùng đăng xuất:
  - xóa phiên và token
  - không bắt buộc xóa tùy chọn “Nhớ đăng nhập”; tùy chọn sẽ quyết định lần đăng nhập tiếp theo
  - nếu chọn behavior cứng thì đăng xuất phải hủy phiên nhớ đăng nhập: xóa cả `remember_login_enabled`, secure token và saved username

Lưu ý: cần thống nhất một trong hai behavior:

- Khuyến nghị: đăng xuất xóa token và username/token session nhưng vẫn giữ cài đặt “Nhớ đăng nhập” cho lần đăng nhập kế tiếp.
- Thay thế: đăng xuất đồng thời tắt tùy chọn “Nhớ đăng nhập”.

## 5. Cập nhật màn hình cài đặt

Trong `settings_screen.dart`:

- Xóa biến local `_isRememberLoginEnabled = true`.
- Dùng `AuthProvider.isRememberLoginEnabled` và `AuthProvider.setRememberLoginEnabled(...)`.
- Khi switch đang bật:
  - chỉ lưu preference và giữ session hiện tại
- Khi switch đang tắt:
  - đặt preference false
  - xóa token đang lưu trong secure storage
  - không tự đăng xuất khỏi phiên hiện tại
- Khi user đăng xuất:
  - gọi `AuthProvider.logout()` thay vì chỉ đẩy state local sang màn hình mới
  - gọi `CartNotifier.clear()` và `FavoriteNotifier.clear()` nếu thiết kế hiện tại yêu cầu
  - nếu logout helper chưa xóa persistence, cập nhật provider để xóa tất cả dữ liệu phiên

Cập nhật cả hành vi logout ở `profile_screen.dart` vì hiện có một luồng đăng xuất riêng đang dùng `AuthProvider.logout()`.

## 6. Cập nhật các file dự kiến

- `lib/core/theme/app_theme.dart`
  - sửa switch theme border
- `lib/features/auth/providers/auth_provider.dart`
  - thêm preference và restore session
- `lib/features/auth/services/auth_service.dart`
  - thêm restore/get session/logout nếu cần
- `lib/features/auth/screens/login_screen.dart`
  - thêm checkbox nhớ đăng nhập và điền saved username
- `lib/features/settings/screens/settings_screen.dart`
  - gắn switch nhớ đăng nhập với provider
- `lib/features/splash/screens/splash_screen.dart`
  - khôi phục phiên trước khi điều hướng
- `lib/features/profile/screens/profile_screen.dart`
  - thống nhất luồng đăng xuất
- `lib/main.dart`
  - truyền dependencies persistence vào `AuthProvider` nếu provider quản lý trực tiếp
- `pubspec.yaml`
  - thêm secure storage nếu chọn implementation production
- test cho provider/service và widget settings/login

## 7. Luồng dữ liệu mong muốn

```text
Login thành công
  -> lưu remember_login_enabled
  -> lưu saved_username nếu bật
  -> lưu accessToken an toàn nếu bật
  -> vào MainLayout với isLoggedIn=true

Mở app / Splash
  -> đọc remember_login_enabled
  -> đọc accessToken
  -> gọi getMe
  -> getMe thành công: isLoggedIn=true
  -> getMe thất bại: clear session; isLoggedIn=false

Đăng xuất
  -> clear ApiClient Authorization
  -> clear AuthProvider user
  -> clear cart/favorite state
  -> xóa session token
  -> điều hướng đến login hoặc main guest theo luồng app

Tắt Nhớ đăng nhập trong Settings
  -> lưu remember_login_enabled=false
  -> xóa token đang lưu
  -> vẫn giữ phiên đăng nhập hiện tại
```

## 8. Test cần làm

### Unit/provider

- Không bật remember: không lưu token và không lưu username.
- Bật remember: lưu đúng preference, username và token.
- Restore session với token hợp lệ: provider có user và authenticated true.
- Restore session với token hết hạn: provider logout/clear session và authenticated false.
- Tắt remember: xóa dữ liệu nhớ đăng nhập.
- Logout: xóa dữ liệu token và user state.

### Widget

- Switch off có border rõ trong light và dark mode.
- Switch remember lấy giá trị từ provider thay vì state local.
- Login điền saved username khi bật remember trước đó.
- Login không điền username nếu remember đã tắt.

### Tích hợp

- Restart app có remember bật: đi thẳng vào trạng thái đã đăng nhập.
- Restart app không remember: không khôi phục phiên.
- Đăng xuất rồi restart app: không tự đăng nhập lại.

## 9. Thứ tự triển khai đề xuất

1. Sửa `SwitchThemeData.trackOutlineColor` để restore border của switch tắt.
2. Thêm persistence cho remember-login vào `AuthProvider`/session adapter.
3. Cập nhật login để nhận `rememberLogin` và saved username.
4. Cập nhật settings để dùng provider thay vì biến local.
5. Cập nhật splash để restore session thay vì luôn `isLoggedIn=false`.
6. Thống nhất logout ở settings và profile.
7. Viết test và chạy `flutter analyze`.

## Hạng mục đã hoàn thành

- [ ] Sửa border switch khi tắt
- [ ] Thêm persistence “Nhớ đăng nhập”
- [ ] Lưu/khôi phục session an toàn
- [ ] Cập nhật màn hình login
- [ ] Cập nhật màn hình settings
- [ ] Cập nhật splash và logout
- [ ] Viết test
