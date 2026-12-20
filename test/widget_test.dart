import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/app/app.dart';

void main() {
  testWidgets('renders the configured application', (tester) async {
    await tester.pumpWidget(const MiniShopApp());
    await tester.pumpAndSettle();

    expect(find.text('Mini Shop'), findsWidgets);
  });
}
