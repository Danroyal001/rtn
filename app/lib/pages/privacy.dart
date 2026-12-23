import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';

@DVPage(
  title: 'Privacy',
  description:
      'What the MyRTN demo keeps: test numbers only, test cards only, no adverts and no tracking, '
      'and how to have anything removed.',
)
@pragma('vm:entry-point')
Widget _privacyPage(BuildContext context) => const PrivacyScreen();
