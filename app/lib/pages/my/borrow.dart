import 'package:flutter/widgets.dart';

import '../../dartvel_client/dartvel_client.dart';

@DVPage(title: 'Borrow airtime', description: 'Borrow RTN airtime now. Your next recharge pays it back, plus a 10% service fee.')
@pragma('vm:entry-point')
Widget _borrowPage(BuildContext context) => const BorrowScreen();
