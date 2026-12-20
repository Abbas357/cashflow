import 'package:cash_flow/boot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the icon and progress bar straight away', (tester) async {
    await tester.pumpWidget(const BootApp(cloud: false));
    expect(find.bySemanticsLabel('Loading Cash Flow'), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    tester.takeException();
  });

  testWidgets('has no Navigator, so it cannot overwrite the web address', (tester) async {
    await tester.pumpWidget(const BootApp(cloud: false));
    expect(find.byType(Navigator), findsNothing);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    tester.takeException();
    expect(find.text('Cash Flow could not start'), findsOneWidget);
    expect(find.byType(Navigator), findsNothing);
  });

  testWidgets('a failing step shows the error and Try again, not an endless logo', (tester) async {
    await tester.pumpWidget(const BootApp(cloud: false));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    tester.takeException();

    expect(find.text('Cash Flow could not start'), findsOneWidget);
    expect(find.text('Something went wrong while opening your books.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Copy details'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    tester.takeException();
    expect(find.text('Cash Flow could not start'), findsOneWidget);
  });
}
