import 'package:flutter_test/flutter_test.dart';
import 'package:mas_rent/main.dart';

void main() {
  testWidgets('App should build without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MasRentApp());
  });
}
