import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:proyek_uas/authentication/services/api_client.dart';
import 'package:proyek_uas/authentication/services/auth_state.dart';
import 'package:proyek_uas/main.dart';

void main() {
  testWidgets('Bottom navigation switches between Plants and Kebun',
      (WidgetTester tester) async {
    final api = ApiClient();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          ChangeNotifierProvider(create: (_) => AuthState(api)),
        ],
        child: const MaterialApp(home: MainPage()),
      ),
    );

    await tester.pump();

    final kebunLabel = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Kebun'),
    );
    final plantsLabel = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Plants'),
    );

    expect(kebunLabel, findsOneWidget);
    expect(plantsLabel, findsOneWidget);

    await tester.tap(plantsLabel);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(kebunLabel);
    await tester.pump(const Duration(milliseconds: 300));

    expect(kebunLabel, findsOneWidget);
  });
}
