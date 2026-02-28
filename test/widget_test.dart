// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mfg_app/app.dart';
import 'package:mfg_app/features/auth/presentation/bloc/auth_provider.dart';
import 'package:mfg_app/features/customer/presentation/bloc/order_provider.dart';
import 'package:mfg_app/features/admin/presentation/bloc/admin_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
          ChangeNotifierProvider(create: (_) => AdminProvider()),
        ],
        child: const MfgApp(),
      ),
    );

    // Verify splash screen renders
    expect(find.text('MFG Connect'), findsOneWidget);
  });
}
