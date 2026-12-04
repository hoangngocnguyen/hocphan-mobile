Kế hoạch cập nhật

Mở rộng User model (user_model.dart):

Thêm class con hoặc model nhẹ UserAddress (address, city, state, postalCode, country) và UserBank (cardType, cardNumber, cardExpire, currency).
Trong User.fromJson, parse thêm json['address'] và json['bank'] (an toàn khi null, không parse các trường thừa như crypto, company...).
Thêm helper format nhanh: shortAddress (vd: "1892 Lincoln Street, Philadelphia") và maskedCard (vd: "Mastercard •••• 7064").

Cập nhật ProfileHeaderCard (profile_header_card.dart):

Khi isLoggedIn == false:
Không tải ảnh URL ngoài cho khách; hiển thị icon người dùng (Icons.person_outline_rounded) rõ ràng, không bị cắt hay trắng.
Ẩn hoàn toàn hàng thống kê (Bài viết, Người theo dõi, Đang theo dõi).
Chỉ hiển thị tiêu đề "Khách hàng", lời nhắc đăng nhập và nút Đăng nhập.
Khi isLoggedIn == true: hiển thị avatar thật từ user.image, user.fullName, user.email và hàng thống kê.

Cập nhật ProfileScreen (profile_screen.dart):

Xác định trạng thái đăng nhập hoàn toàn qua AuthProvider: final loggedIn = user != null;.
Khi loggedIn == false: ẩn toàn bộ các mục cá nhân (Đơn hàng, Dashboard Admin, Địa chỉ giao hàng, Phương thức thanh toán, Sản phẩm yêu thích, nút Đăng xuất), chỉ hiển thị ProfileHeaderCard với nút Đăng nhập.
Khi loggedIn == true:
Dashboard Admin chỉ hiển thị khi user.isAdmin (role == 'admin').
Địa chỉ giao hàng: subtitle lấy từ user.address?.shortAddress; bấm vào mở BottomSheet/Dialog hiển thị đầy đủ địa chỉ, thành phố, bang, mã bưu điện, quốc gia.
Phương thức thanh toán: subtitle lấy từ user.bank?.maskedCard; bấm vào mở BottomSheet/Dialog hiển thị loại thẻ, số thẻ đã che (•••• •••• •••• 7064), ngày hết hạn và loại tiền tệ.