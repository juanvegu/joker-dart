import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joker_http/joker_http.dart';
import 'package:joker_http_native_example/main.dart';

void main() {
  tearDown(Joker.stop);

  const activeStatus = '✅ Joker activo - Interceptando requests';
  const inactiveStatus = '❌ Joker inactivo - Requests reales';
  const firstPost =
      'sunt aut facere repellat provident occaecati excepturi optio reprehenderit';

  Future<void> toggleJoker(WidgetTester tester) async {
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the initial state', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Joker HTTP Example'), findsOneWidget);
    expect(find.text('Joker no está activo'), findsOneWidget);
    expect(find.text('Presiona un botón para cargar datos'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNWidgets(2));
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('the switch starts and stops Joker', (tester) async {
    await tester.pumpWidget(const MyApp());

    await toggleJoker(tester);
    expect(Joker.isActive, isTrue);
    expect(find.text(activeStatus), findsOneWidget);

    await toggleJoker(tester);
    expect(Joker.isActive, isFalse);
    expect(find.text(inactiveStatus), findsOneWidget);
  });

  testWidgets('shows a progress indicator and then the stubbed posts', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await toggleJoker(tester);

    await tester.tap(find.text('Cargar Posts'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(firstPost), findsOneWidget);
  });

  testWidgets('loading users replaces the posts', (tester) async {
    await tester.pumpWidget(const MyApp());
    await toggleJoker(tester);

    await tester.tap(find.text('Cargar Posts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cargar Usuarios'));
    await tester.pumpAndSettle();

    expect(find.text(firstPost), findsNothing);
    expect(find.textContaining('@'), findsWidgets);
  });

  testWidgets('shows an error when the request fails', (tester) async {
    await tester.pumpWidget(const MyApp());

    // Without Joker, flutter_test answers every request with a 400.
    await tester.tap(find.text('Cargar Posts'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Error cargando posts'), findsOneWidget);
  });
}
