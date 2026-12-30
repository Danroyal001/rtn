// Owner, 30 Dec 2026: no free trials in any app, and every app says
// "© <year> SigmaDev Digital Ltd" as a real link. RTN has no tools page of its
// own, so it points at the tools index.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rtn_app/dartvel_client/dartvel_client.dart';
import 'package:rtn_app/components/privacy.dart' show privacySections;
import 'package:rtn_app/styles/theme.dart';

void main() {
  final RegExp trialWords = RegExp(
    r'free trial|\btrial\b|trialDays|trial_end|isTrial|days? free|month free|first month|start free|try (it )?free',
    caseSensitive: false,
  );
  final RegExp personalCopyright = RegExp(r'(©|&copy;|copyright)[^\n]*Daniel Effiong|Made by Daniel Effiong', caseSensitive: false);

  Iterable<File> shippedSources() => <Directory>[Directory('lib'), Directory('assets'), Directory('web')]
      .where((Directory dir) => dir.existsSync())
      .expand((Directory dir) => dir.listSync(recursive: true))
      .whereType<File>()
      .where((File file) => RegExp(r'\.(dart|json|html|md|txt|ya?ml)$').hasMatch(file.path));

  test('no free trial wording or logic in shipped sources', () {
    final List<String> hits = <String>[
      for (final File file in shippedSources())
        for (final String line in file.readAsLinesSync())
          if (trialWords.hasMatch(line)) '${file.path}: $line',
    ];
    expect(hits, isEmpty);
  });

  test('no personal copyright in shipped sources', () {
    final List<String> hits = <String>[
      for (final File file in shippedSources())
        for (final String line in file.readAsLinesSync())
          if (personalCopyright.hasMatch(line)) '${file.path}: $line',
    ];
    expect(hits, isEmpty);
  });

  test('the privacy page names the company, not the old business name', () {
    final String policy = privacySections.map(((String, String) part) => part.$2).join(' ');
    expect(policy, contains('SigmaDev Digital Ltd'));
    expect(policy, isNot(contains('BN 8969161')));
  });

  test('the frame puts the notice on every public page', () {
    final String frame = File('lib/components/frame.dart').readAsStringSync();
    expect(frame, contains('CompanyNotice()'));
    expect(frame, contains('DVRoutes.privacy'));
  });

  testWidgets('the notice is a same-tab link to the tools page, with a label and tooltip', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(theme: rtnTheme(Brightness.light), home: const Material(child: CompanyNotice())));
    final Finder notice = find.text('© ${DateTime.now().year} SigmaDev Digital Ltd');
    expect(notice, findsOneWidget);
    final DVNavLink link = tester.widget<DVNavLink>(find.ancestor(of: notice, matching: find.byType(DVNavLink)));
    expect(link.externalUrl, 'https://tools.sigmadev.digital/');
    expect(link.target, DVLinkTarget.sameTab);
    expect(link.semanticLabel, 'SigmaDev Digital Ltd: more apps');
    expect(find.byTooltip('SigmaDev Digital Ltd: more apps'), findsOneWidget);
  });
}
