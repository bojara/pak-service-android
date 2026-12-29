import 'package:flutter_test/flutter_test.dart';
import 'package:pak_service/main.dart';

void main() {
  testWidgets('صفحه اصلی پاک سرویس نمایش داده می‌شود', (tester) async {
    await tester.pumpWidget(const PakServiceApp());
    expect(find.text('پاک سرویس'), findsOneWidget);
    expect(find.text('راهنمای هوشمند لوازم خانگی'), findsOneWidget);
  });
}
