/// Kiểm tra mật khẩu mạnh cho đăng ký & đổi mật khẩu:
/// Tối thiểu 8 ký tự, có chữ hoa, chữ thường, chữ số, ký tự đặc biệt và không chứa khoảng trắng.
String? kiemTraMatKhauManh(String? value, {String nhan = 'Mật khẩu'}) {
  final s = value ?? '';
  if (s.length < 8) {
    return '$nhan phải có ít nhất 8 ký tự';
  }
  if (RegExp(r'\s').hasMatch(s)) {
    return '$nhan không được chứa khoảng trắng';
  }
  if (!RegExp(r'[A-Z]').hasMatch(s)) {
    return '$nhan phải chứa ít nhất 1 chữ in hoa (A-Z)';
  }
  if (!RegExp(r'[a-z]').hasMatch(s)) {
    return '$nhan phải chứa ít nhất 1 chữ thường (a-z)';
  }
  if (!RegExp(r'[0-9]').hasMatch(s)) {
    return '$nhan phải chứa ít nhất 1 chữ số (0-9)';
  }
  if (!RegExp(r'[^A-Za-z0-9\s]').hasMatch(s)) {
    return '$nhan phải chứa ít nhất 1 ký tự đặc biệt (VD: @, #, \$, !)';
  }
  return null;
}
