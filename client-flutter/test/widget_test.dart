import 'package:flutter_test/flutter_test.dart';
import 'package:ecotour_client/main.dart';

void main() {
  testWidgets('EcoTour app smoke test - hien thi man hinh Dang nhap NhomNoName', (WidgetTester tester) async {
    await tester.pumpWidget(const EcoTourClientApp());

    expect(find.text('EcoTour Cần Giờ Vũng Tàu - NhomNoName'), findsOneWidget);
    expect(find.text('ĐĂNG NHẬP'), findsOneWidget);
  });
}
