import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasircuci_mobile/pages/role_select_page.dart';

void main() {
  testWidgets('RoleSelectPage renders Kasir and Admin options', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RoleSelectPage(onSelectKasir: () {}, onSelectAdmin: () {}),
      ),
    );

    expect(find.text('Masuk sebagai Kasir'), findsOneWidget);
    expect(find.text('Masuk sebagai Admin'), findsOneWidget);
  });
}
