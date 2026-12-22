import 'package:flutter_test/flutter_test.dart';
import 'package:f6_congviec/main.dart';

void main() {
  testWidgets('App khởi chạy hiển thị danh sách công việc', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Kiểm tra tiêu đề AppBar
    expect(find.text('Danh sách công việc'), findsOneWidget);

    // Kiểm tra hiển thị công việc đầu tiên
    expect(find.textContaining('Công việc 1'), findsOneWidget);
  });
}
