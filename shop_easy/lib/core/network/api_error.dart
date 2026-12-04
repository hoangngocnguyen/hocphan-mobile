import 'package:dio/dio.dart';

String errorMessage(Object e) {
  if (e is DioException) {
    final code = e.response?.statusCode;
    if (code == null) {
      return 'Không kết nối được máy chủ. Kiểm tra mạng và thử lại.';
    }
    if (code == 400) return 'Tên đăng nhập hoặc mật khẩu không đúng.';
    if (code == 401) return 'Phiên đăng nhập đã hết hạn.';
    if (code == 404) return 'Không tìm thấy dữ liệu.';
  }
  return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
}
