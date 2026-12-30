// MyRTN's front page and sign-in are built from a real line, not a template:
// the balance and data meter, the bundles RTN sells, the USSD codes, and an
// SMS from RTN beside the sign-in form. At phone, tablet and desktop widths in
// both themes, with no backend to answer.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rtn_app/dartvel_client/dartvel_client.dart';
import 'package:rtn_app/styles/theme.dart';
import 'package:dartvel_flutter/testing.dart';

/// Tall enough that the lazily built front page lays out every band, down to the last way in.
Future<void> show(WidgetTester tester, Widget screen, {required Brightness brightness, required double width}) async {
  tester.view.physicalSize = Size(width, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(MaterialApp(theme: rtnTheme(brightness), home: Material(child: screen)));
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
}

Iterable<DVNavLink> linksTo(WidgetTester tester, DVRouteTarget target) =>
    tester.widgetList<DVNavLink>(find.byType(DVNavLink, skipOffstage: false)).where((DVNavLink link) => link.to == target);

void main() {
  setUpAll(() => DV.global<ThemeChoice>(const ThemeChoice()));

  for (final double width in <double>[360, 390, 1024, 1366]) {
    for (final Brightness brightness in Brightness.values) {
      testWidgets('front page at ${width.toInt()} px, ${brightness.name}: a sample line, bundles, USSD codes, one way in', (
        WidgetTester tester,
      ) async {
        await show(tester, const WelcomeScreen(), brightness: brightness, width: width);
        expect(tester.takeException(), isNull);
        // The line itself: number, airtime, the data meter and its bundles.
        expect(find.text('SAMPLE LINE', skipOffstage: false), findsOneWidget);
        expect(find.text('0999 000 0001', skipOffstage: false), findsWidgets);
        expect(find.textContaining('left across 2 bundles', skipOffstage: false), findsOneWidget);
        // The real catalogue, as RTN sells it.
        for (final String bundle in <String>['Daily 100MB', 'Weekly 1GB', 'Weekend 2GB', 'Monthly 3GB', 'Monthly 10GB', 'Monthly 25GB']) {
          expect(find.text(bundle, skipOffstage: false), findsWidgets, reason: bundle);
        }
        // No data? The codes, each with what it does.
        for (final String code in <String>['*123#', '*123*1#', '*312#', '*303#', '*555*PIN#']) {
          expect(find.text(code, skipOffstage: false), findsOneWidget, reason: code);
        }
        expect(find.text('Dial a code when you have no data', skipOffstage: false), findsOneWidget);
        // One way in; the console and privacy stay as quiet links.
        expect(linksTo(tester, DVRoutes.signin), hasLength(2));
        expect(linksTo(tester, DVRoutes.operator), isNotEmpty);
        expect(linksTo(tester, DVRoutes.privacy), isNotEmpty);
        // Not the old eight-card grid.
        expect(find.text('Balance and data meter', skipOffstage: false), findsNothing);
        expect(find.textContaining('not linked to any mobile operator', skipOffstage: false), findsOneWidget);
      });
    }
  }

  for (final double width in <double>[360, 1366]) {
    for (final Brightness brightness in Brightness.values) {
      testWidgets('sign-in at ${width.toInt()} px, ${brightness.name}: the SMS from RTN beside the form', (WidgetTester tester) async {
        await show(tester, const SignInScreen(), brightness: brightness, width: width);
        expect(tester.takeException(), isNull);
        expect(find.text('Sign in to MyRTN'), findsOneWidget);
        expect(find.textContaining('Your MyRTN code is', skipOffstage: false), findsOneWidget);
        expect(find.textContaining('0999 000 0050', skipOffstage: false), findsOneWidget);
        expect(find.dvTooltip('Send me a code: send a sign-in code by SMS to this number'), findsOneWidget);
        expect(linksTo(tester, DVRoutes.index), isNotEmpty);
      });
    }
  }
}
