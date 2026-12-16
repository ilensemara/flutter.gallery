import 'package:flutter_test/flutter_test.dart';
import 'package:eco_point/main.dart';

void main() {
  testWidgets('EcoPointApp renders intro screen when logged out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EcoPointApp(isLoggedIn: false));
    await tester.pump();
    expect(find.text('Menabung Dengan Sampah'), findsOneWidget);
  });
}
