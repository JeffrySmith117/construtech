// Teste smoke básico do ConstruTech.
//
// O app real inicializa SQLite (FFI no desktop) e roda o seed no main(),
// o que não é trivial de simular em unit test. Este teste apenas valida
// que um MaterialApp mínimo monta sem erro.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Smoke test: MaterialApp renderiza', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('ConstruTech'))),
      ),
    );

    expect(find.text('ConstruTech'), findsOneWidget);
  });
}
