import 'package:flutter_test/flutter_test.dart';
import 'package:growsync_control_center/app.dart';

void main() {
  testWidgets('Splash shows GrowSync branding', (WidgetTester tester) async {
    await tester.pumpWidget(const GrowSyncApp());
    expect(find.text('GrowSync'), findsWidgets);
    // Complete splash timer + animations so no pending timers remain.
    await tester.pump(const Duration(seconds: 5));
  });
}
