// The privacy policy: what MyRTN and the demo network keep, and how to have it removed.
// App stores link to this page, so it is public and reads the same signed in or out.
import 'package:material_ui/material_ui.dart';

import '../dartvel_client/dartvel_client.dart';

/// The policy, one (heading, text) pair per part. Public: a functional widget body may only name public things.
const List<(String, String)> privacySections = <(String, String)>[
  (
    'Who runs it',
    'MyRTN and the RTN demo network are run by SigmaDev Digital (business name BN 8969161, Nigeria). '
        'RTN is an open-source demo. It is not a real mobile network and is not linked to any mobile operator.',
  ),
  (
    'Only test numbers',
    'You sign in with a test number from 0999 000 0001 to 0999 000 0050. These numbers are in a range set '
        'aside for testing and belong to no real person. No real text messages are sent: the sign-in code is '
        'shown on the page.',
  ),
  (
    'What the demo network keeps',
    'Everything you do on a test line is saved on the demo network so the app can show it back to you: '
        'balances, bundles you buy, recharges, transfers, loans, reward points, care chats and messages. '
        'A cookie keeps you signed in. Like every website, our server sees your IP address when your phone '
        'or browser asks for a page. Other visitors who sign in with the same test number can see the same line.',
  ),
  (
    'Cards',
    'Card recharges go to MockPay, a pretend payment service. No money moves and nothing is charged. '
        'Use a test card number only, never a real bank card. The demo keeps only the last 4 digits of the '
        'card number. The full number and the security code are not saved.',
  ),
  (
    'No advertising or tracking',
    'There are no adverts, no tracking analytics and no third-party scripts. Nothing is sold or shared.',
  ),
  (
    'Where it is kept',
    'The demo network runs on our own server in the European Union. Its data can be reset at any time.',
  ),
  (
    'Your choices',
    'Do not type anything personal into the demo. To have something removed, or to ask what we hold, '
        'email info@sigmadev.digital and name the test number you used. We do it within 30 days.',
  ),
  (
    'The law',
    'We handle personal data under the Nigeria Data Protection Act 2023. Questions or complaints: '
        'info@sigmadev.digital.',
  ),
];

@DVFunctionalWidget()
Widget _privacyScreen(BuildContext context) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  return Screen(<Widget>[
    const PageTitle(
      'Privacy',
      subtitle:
          'Last updated 23 December 2026. In short: MyRTN is a demo. It uses test numbers and test cards. '
          'Do not type personal details into it.',
    ),
    for (final (String heading, String body) in privacySections)
      DVBox.list(<Widget>[
        SectionTitle(heading),
        DVText(body).modifier(DVModifier().fontSize(16).lineHeight(1.5).color(colors.onSurface)),
      ], spacing: 4),
  ]);
}
