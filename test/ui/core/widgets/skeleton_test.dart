import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );

  testWidgets('esqueleto do texto mostra blocos e anima', (tester) async {
    await pump(tester, const ReaderTextSkeleton());
    expect(find.byType(SkeletonBone), findsWidgets);
    expect(find.bySemanticsLabel('A carregar o texto'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
  });

  testWidgets('esqueleto da partitura mostra a etiqueta do passo', (tester) async {
    await pump(tester, const HymnScoreSkeleton(message: 'A descarregar a partitura…'));
    expect(find.text('A descarregar a partitura…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('esqueletos da lista, da grelha e do cartão aleatório', (tester) async {
    await pump(tester, const ListSkeleton(count: 3));
    expect(find.bySemanticsLabel('A carregar'), findsOneWidget);
    await pump(
      tester,
      const SingleChildScrollView(child: Column(children: [RandomCardSkeleton(), HymnGridSkeleton()])),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
  });
}
