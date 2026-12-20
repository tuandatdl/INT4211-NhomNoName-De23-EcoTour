import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecotour_client/main.dart';
import 'package:ecotour_client/screens/auth/change_password_screen.dart';
import 'package:ecotour_client/screens/auth/edit_profile_screen.dart';

void main() {
  testWidgets('EcoTour app smoke test - hien thi man hinh Dang nhap', (WidgetTester tester) async {
    await tester.pumpWidget(const EcoTourClientApp());

    expect(find.text('EcoTour Cần Giờ – Vũng Tàu'), findsOneWidget);
    expect(find.text('ĐĂNG NHẬP'), findsOneWidget);
  });

  testWidgets('EcoTourHomeScreen hien thi thanh dieu huong noi 3 tab', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: EcoTourHomeScreen()));

    expect(find.text('Khám phá'), findsOneWidget);
    expect(find.text('Chuyến đi của tôi'), findsOneWidget);
    expect(find.text('Tài khoản'), findsOneWidget);
  });

  testWidgets('ThongTinCaNhanScreen hien thi va kiem tra hop le ho ten', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ThongTinCaNhanScreen(
          hoTenBanDau: 'Bùi Quang Duy',
          emailBanDau: 'khach2@gmail.com',
          sdtBanDau: '0904567890',
          vaiTro: 'KHACH',
          taoLuc: '2026-11-06T07:20:00.000Z',
        ),
      ),
    );

    expect(find.text('Bùi Quang Duy'), findsOneWidget);
    expect(find.text('khach2@gmail.com'), findsOneWidget);
    expect(find.text('0904567890'), findsOneWidget);
    expect(find.text('06/11/2026'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.tap(find.text('LƯU THÔNG TIN'));
    await tester.pump();
    expect(find.text('Họ và tên phải có ít nhất 2 ký tự'), findsOneWidget);
  });

  testWidgets('DoiMatKhauScreen kiem tra mat khau manh va khop mat khau moi', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DoiMatKhauScreen()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '123456');
    await tester.enterText(fields.at(1), 'abcdef12');
    await tester.enterText(fields.at(2), 'abcdef12');

    await tester.ensureVisible(find.text('CẬP NHẬT MẬT KHẨU'));
    await tester.tap(find.text('CẬP NHẬT MẬT KHẨU'));
    await tester.pump();
    expect(find.text('Mật khẩu mới phải chứa ít nhất 1 chữ in hoa (A-Z)'), findsOneWidget);

    await tester.enterText(fields.at(1), 'EcoTour@2026');
    await tester.enterText(fields.at(2), 'KhongKhop@1');
    await tester.tap(find.text('CẬP NHẬT MẬT KHẨU'));
    await tester.pump();
    expect(find.text('Mật khẩu nhập lại không khớp'), findsOneWidget);
  });
}
