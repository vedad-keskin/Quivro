import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quivro_mobile/core/theme.dart';
import 'package:quivro_mobile/widgets/update_visuals.dart';

void main() {
  testWidgets('progress animates without idle artifacts or resizing the page', (
    tester,
  ) async {
    Widget screen(double? value, {bool show = true, bool reduced = false}) =>
        MaterialApp(
          theme: buildQuivroTheme(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: UpdateLayout(
                enabled: true,
                panel: show
                    ? UpdateProgress(
                        value: value,
                        color: Colors.amber,
                        backgroundColor: Colors.grey,
                        label: 'Download',
                      )
                    : null,
                child: const SizedBox.expand(key: ValueKey('content')),
              ),
            ),
          ),
        );
    await tester.pumpWidget(screen(.1, show: false));
    final bounds = tester.getRect(find.byKey(const ValueKey('content')));
    expect(bounds, tester.getRect(find.byType(Scaffold)));
    expect(find.text('Google Play'), findsNothing);
    await tester.pumpWidget(screen(.1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getRect(find.byKey(const ValueKey('content'))), bounds);
    await tester.pumpWidget(screen(.8));
    await tester.pump(const Duration(milliseconds: 100));
    double? fill() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value;
    expect(fill(), greaterThan(.1));
    expect(fill(), lessThan(.8));
    await tester.pump(const Duration(milliseconds: 400));
    expect(fill(), .8);
    expect(find.textContaining('%'), findsNothing);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .semanticsValue,
      '80%',
    );
    await tester.pumpWidget(screen(.3, reduced: true));
    await tester.pump();
    expect(fill(), .3);
    await tester.pumpWidget(screen(.3, show: false));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getRect(find.byKey(const ValueKey('content'))), bounds);
    expect(find.text('Google Play'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
