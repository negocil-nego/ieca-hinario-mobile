import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: Scaffold(body: child)));

  testWidgets('botões desativados sem anterior nem próximo', (tester) async {
    await pump(tester, const ContentNavButtons());
    expect(tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed, isNull);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });

  testWidgets('Anterior chama onPrevious', (tester) async {
    var called = false;
    await pump(tester, ContentNavButtons(hasPrevious: true, onPrevious: () => called = true));
    await tester.tap(find.text('Anterior'));
    expect(called, isTrue);
  });

  testWidgets('Próximo mostra o rótulo e chama onNext', (tester) async {
    var called = false;
    await pump(tester, ContentNavButtons(hasNext: true, nextLabel: 'Próximo: Hino 2', onNext: () => called = true));
    expect(find.text('Próximo: Hino 2'), findsOneWidget);
    await tester.tap(find.text('Próximo: Hino 2'));
    expect(called, isTrue);
  });
}
