import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:f6_congviec/main.dart';

void main() {
  setUp(() => themeModeNotifier.value = ThemeMode.light);
  testWidgets('Hoàn tác xóa việc đã xong giữ cả việc vừa thêm', (t) async {
    await t.pumpWidget(const MyApp());
    await t.tap(find.byType(PopupMenuButton<String>));
    await t.pumpAndSettle();
    await t.tap(find.text('Xóa việc đã xong'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Thêm công việc'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'Viec moi sau khi xoa');
    await t.tap(find.text('Thêm'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('HOÀN TÁC'));
    await t.pumpAndSettle();
    await t.tap(find.text('Thống kê'));
    await t.pumpAndSettle();
    expect(find.text('9 / 26 việc đã xong'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('Thống kê, đổi theme, xóa tất cả và hoàn tác', (t) async {
    await t.pumpWidget(const MyApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Thống kê'));
    await t.pumpAndSettle();
    expect(find.text('9 / 25 việc đã xong'), findsOneWidget);
    await t.tap(find.text('Cài đặt'));
    await t.pumpAndSettle();
    await t.tap(find.text('Chế độ tối'));
    await t.pumpAndSettle();
    expect(themeModeNotifier.value, ThemeMode.dark);
    await t.tap(find.text('Xóa toàn bộ công việc'));
    await t.pumpAndSettle();
    await t.tap(find.text('Xóa hết'));
    await t.pumpAndSettle();
    await t.tap(find.text('HOÀN TÁC'));
    await t.pumpAndSettle();
    await t.tap(find.text('Thống kê'));
    await t.pumpAndSettle();
    expect(find.text('9 / 25 việc đã xong'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('Thêm việc, kiểm tra tên trống và hủy hạn chót', (t) async {
    await t.pumpWidget(const MyApp());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Thêm công việc'));
    await t.pumpAndSettle();
    await t.tap(find.text('Thêm'));
    await t.pumpAndSettle();
    expect(find.text('Không được để trống'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), 'Kiem thu F6');
    await t.pumpAndSettle();
    await t.tap(find.text('Thêm'));
    await t.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('Thống kê'));
    await t.pumpAndSettle();
    expect(find.text('9 / 26 việc đã xong'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
