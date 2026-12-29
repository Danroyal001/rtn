// The public front page: a real line as MyRTN shows it (airtime, the data
// meter and its bundles), the bundles RTN sells, the USSD codes for when there
// is no data, and the way in.
import 'package:material_ui/material_ui.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/money.dart';
import '../styles/theme.dart';

/// A bundle RTN sells: its name, price in kobo, validity and offer line.
/// The same catalogue as the core (`core/crates/rtn-core/src/catalog.rs`).
typedef CatalogBundle = ({String name, int price, String validity, String offer});

const List<CatalogBundle> catalogBundles = <CatalogBundle>[
  (name: 'Daily 100MB', price: 10000, validity: '1 day', offer: ''),
  (name: 'Weekly 1GB', price: 50000, validity: '7 days', offer: ''),
  (name: 'Weekend 2GB', price: 40000, validity: '3 days', offer: 'Friday to Sunday'),
  (name: 'Monthly 3GB', price: 150000, validity: '30 days', offer: ''),
  (name: 'Monthly 10GB', price: 350000, validity: '30 days', offer: 'Best value'),
  (name: 'Monthly 25GB', price: 750000, validity: '30 days', offer: ''),
];

/// RTN's USSD codes and what each one does.
const List<(String, String)> ussdHelp = <(String, String)>[
  ('*123#', 'The main menu'),
  ('*123*1#', 'Your balance'),
  ('*312#', 'Data bundles'),
  ('*303#', 'Borrow airtime'),
  ('*555*PIN#', 'Recharge from a voucher'),
];

/// Everything else a line can do in MyRTN.
const List<(IconData, String, String)> lineServices = <(IconData, String, String)>[
  (Icons.bolt_outlined, 'Recharge', 'Use a voucher PIN or a bank card, for any RTN number.'),
  (Icons.swap_horiz, 'Send airtime and data', 'To any RTN line. You confirm with your PIN. Sending airtime costs ₦10.'),
  (Icons.handshake_outlined, 'Borrow', 'Get airtime now. Your next recharge pays it back, plus a 10% fee.'),
  (Icons.card_giftcard, 'Rewards', 'Get 1 point for every ₦10. Spend points on bonus data.'),
  (Icons.receipt_long_outlined, 'History and receipts', 'A receipt for every transaction.'),
  (Icons.support_agent, 'Support', 'The assistant answers right away. Ask for an agent any time.'),
];

@DVFunctionalWidget()
Widget _welcomeScreen(BuildContext context) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  final DVSession? session = DV.Session.watch(context);
  final bool signedIn = '${session?.claims['role'] ?? ''}' == 'subscriber';
  final double width = MediaQuery.sizeOf(context).width;
  final bool wide = width >= 900;
  final double gutter = width < 480 ? 16 : (width < 1100 ? 32 : 48);

  Widget band(Widget child, {Color? color, double top = 48, double bottom = 48}) => DVBox(
    DVBox(child, const DVModifier().maxWidth(1120).centered()),
    DVModifier().paddingOnly(left: gutter, right: gutter, top: top, bottom: bottom).backgroundColor(color ?? Colors.transparent),
  );

  final Widget words = DVBox.list(
    <Widget>[
      DVText('MYRTN').modifier(
        const DVModifier().fontSize(12).letterSpacing(1.4).fontWeight(FontWeight.w800).color(colors.secondary),
      ),
      DVText('Your airtime and data in one place.').modifier(
        DVModifier()
            .fontSize(width < 600 ? 38 : 52)
            .lineHeight(1.05)
            .letterSpacing(-1)
            .fontWeight(FontWeight.w800)
            .semanticHeading(1),
      ),
      DVBox(
        DVText(
          'See your airtime, your bundles and when each one ends. Buy data, recharge, send airtime, or '
          'borrow airtime when you run low. Sign in with your number. We text you a code.',
        ).modifier(DVModifier().fontSize(width < 600 ? 16.5 : 18).lineHeight(1.5).color(colors.onSurfaceVariant)),
        const DVModifier().maxWidth(520),
      ),
      DVBox(null, const DVModifier().height(4)),
      DVBox.wrapLine(<Widget>[
        WayIn(signedIn: signedIn),
      ], spacing: 12),
      DVBox.wrapLine(<Widget>[
        const TextLink(DVRoutes.operator, 'Operator console', tooltip: 'Sign in to the RTN operator console'),
        const TextLink(DVRoutes.privacy, 'Privacy', tooltip: 'Privacy: what the MyRTN demo keeps'),
      ], spacing: 20),
    ],
    spacing: 16,
    crossAlign: DVCrossAlign.start,
  );

  final Widget hero = DVBox(
    DVBox(
      wide
          ? DVBox.row(<Widget>[
              Expanded(flex: 5, child: words),
              DVBox(null, const DVModifier().width(48)),
              const Expanded(flex: 5, child: SampleLine()),
            ], crossAlign: DVCrossAlign.center)
          : DVBox.list(<Widget>[words, const SampleLine()], spacing: 32),
      const DVModifier().maxWidth(1120).centered(),
    ),
    DVModifier()
        .paddingOnly(left: gutter, right: gutter, top: wide ? 56 : 24, bottom: wide ? 64 : 40)
        .gradient(
          RadialGradient(
            center: const Alignment(0.7, -1.2),
            radius: 1.4,
            colors: <Color>[RtnColors.teal.withValues(alpha: 0.22), colors.surface],
          ),
        ),
  );

  return DVBox.scrollableList(<Widget>[
    hero,
    band(const DialACode(), color: RtnColors.tealDeep),
    band(const BundleShelf()),
    band(const LineServices(), color: colors.primary.withValues(alpha: 0.05)),
    band(
      DVBox.list(
        <Widget>[
          DVText('Sign in with just your number.').modifier(
            DVModifier().fontSize(width < 600 ? 26 : 32).fontWeight(FontWeight.w800).letterSpacing(-0.5).semanticHeading(2),
          ),
          DVText('There is no password. We text a code to your RTN line. RTN will never ask you for that code.')
              .modifier(DVModifier().fontSize(16).lineHeight(1.5).color(colors.onSurfaceVariant)),
          DVBox(null, const DVModifier().height(4)),
          const WayIn(signedIn: false, label: 'Sign in with your number'),
          DVBox(null, const DVModifier().height(16)),
          DVText(
            'RTN is an independent, open-source demo network. It is not linked to any mobile operator. '
            'Its numbers (0999…) are in a range set aside for testing.',
          ).modifier(DVModifier().fontSize(13).lineHeight(1.45).color(colors.onSurfaceVariant)),
        ],
        spacing: 10,
        crossAlign: DVCrossAlign.start,
      ),
    ),
  ]);
}

/// The one way in: sign in, or open MyRTN when already signed in.
@DVFunctionalWidget()
Widget _wayIn(BuildContext context, {required bool signedIn, String label = 'Sign in with your number'}) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  final String words = signedIn ? 'Open MyRTN' : label;
  return DVNavLink(
    to: signedIn ? DVRoutes.my : DVRoutes.signin,
    semanticLabel: words,
    child: DVBox.row(
      <Widget>[
        Icon(signedIn ? Icons.arrow_forward : Icons.sms_outlined, size: 20, color: colors.onPrimary),
        DVText(words).modifier(DVModifier().color(colors.onPrimary).fontWeight(FontWeight.w800).fontSize(16)),
      ],
      spacing: 10,
      modifier: DVModifier()
          .paddingSymmetric(horizontal: 22, vertical: 14)
          .rounded(14)
          .backgroundColor(colors.primary)
          .tooltip(signedIn ? 'Open MyRTN: go to your home screen' : '$words: we text a code to your RTN line'),
    ),
  );
}

/// A line as MyRTN's home screen shows it, with sample figures: the airtime
/// card and the data meter with its two bundles.
@DVFunctionalWidget()
Widget _sampleLine(BuildContext context) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  const int weeklyLeft = 812 * mb;
  const int bonusLeft = 250 * mb;
  Widget bundleRow(String name, int left, String until) => DVBox.row(
    <Widget>[
      Expanded(child: DVText(name).modifier(const DVModifier().fontWeight(FontWeight.w700))),
      DVText(dataSize(left)).modifier(const DVModifier().fontWeight(FontWeight.w800)),
      DVText(until).modifier(
        DVModifier()
            .paddingSymmetric(horizontal: 10, vertical: 4)
            .rounded(999)
            .backgroundColor(colors.primary.withValues(alpha: 0.14))
            .color(colors.primary)
            .fontSize(12)
            .fontWeight(FontWeight.w700),
      ),
    ],
    spacing: 10,
    crossAlign: DVCrossAlign.center,
  );
  return DVBox.list(
    <Widget>[
      DVBox.row(<Widget>[
        Expanded(
          child: DVText('SAMPLE LINE').modifier(
            DVModifier().fontSize(12).letterSpacing(1.4).fontWeight(FontWeight.w800).color(colors.onSurfaceVariant),
          ),
        ),
        DVText('Pulse plan').modifier(DVModifier().fontSize(13).color(colors.onSurfaceVariant)),
      ], spacing: 8),
      DVBox.list(
        <Widget>[
          DVText('0999 000 0001').modifier(DVModifier().color(Colors.white.withValues(alpha: 0.85)).fontWeight(FontWeight.w700)),
          DVText('Airtime').modifier(DVModifier().color(Colors.white.withValues(alpha: 0.85)).paddingOnly(top: 6)),
          DVText(naira(124000)).modifier(const DVModifier().fontSize(36).fontWeight(FontWeight.w800).color(Colors.white)),
          DVBox.wrapLine(<Widget>[
            DVText('No loan').modifier(const DVModifier().color(Colors.white)),
            DVText('86 points').modifier(const DVModifier().color(Colors.white)),
          ], spacing: 16),
        ],
        spacing: 2,
        modifier: const DVModifier()
            .padding(20)
            .rounded(20)
            .gradient(
              LinearGradient(
                colors: <Color>[RtnColors.teal, Color.lerp(RtnColors.teal, RtnColors.rust, 0.35)!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
      ),
      DVBox.row(
        <Widget>[
          DVBox.stack(<Widget>[
            DVBox(
              CircularProgressIndicator(
                value: (weeklyLeft + bonusLeft) / (1024 * mb + bonusLeft),
                strokeWidth: 8,
                backgroundColor: colors.surfaceContainerHighest,
                semanticsLabel: 'Data left',
                semanticsValue: '${((weeklyLeft + bonusLeft) / (1024 * mb + bonusLeft) * 100).round()}',
              ),
              const DVModifier().width(76).height(76),
            ),
            DVBox(
              Icon(Icons.signal_cellular_alt, color: colors.primary),
              const DVModifier().width(76).height(76).align(Alignment.center),
            ),
          ], modifier: const DVModifier().width(76).height(76)),
          Expanded(
            child: DVBox.list(<Widget>[
              DVText('Data').modifier(DVModifier().color(colors.onSurfaceVariant)),
              DVText(dataSize(weeklyLeft + bonusLeft)).modifier(const DVModifier().fontSize(28).fontWeight(FontWeight.w800)),
              DVText('Data left across 2 bundles').modifier(DVModifier().color(colors.onSurfaceVariant).fontSize(13)),
            ], spacing: 2),
          ),
        ],
        spacing: 16,
        crossAlign: DVCrossAlign.center,
      ),
      bundleRow('Weekly 1GB', weeklyLeft, '5 days left'),
      bundleRow('Bonus 250MB', bonusLeft, '3 days left'),
    ],
    spacing: 14,
    modifier: DVModifier()
        .padding(18)
        .rounded(28)
        .backgroundColor(dark ? const Color(0xFF151D1D) : Colors.white)
        .border(Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)))
        .shadow(<BoxShadow>[BoxShadow(color: RtnColors.teal.withValues(alpha: 0.14), blurRadius: 48, offset: const Offset(0, 24))]),
  );
}

/// No data? The USSD codes, as a phone's screen shows them: on dark teal in
/// both themes, codes in large monospace.
@DVFunctionalWidget()
Widget _dialACode(BuildContext context) {
  final bool wide = MediaQuery.sizeOf(context).width >= 760;
  Widget code(String dial, String meaning) => DVBox.list(
    <Widget>[
      DVText(dial).modifier(
        DVModifier().fontFamily('monospace').fontSize(wide ? 30 : 26).fontWeight(FontWeight.w700).color(RtnColors.rustLight),
      ),
      DVText(meaning).modifier(DVModifier().fontSize(15).color(Colors.white.withValues(alpha: 0.85))),
    ],
    spacing: 4,
    crossAlign: DVCrossAlign.start,
    modifier: (wide ? const DVModifier().width(200) : const DVModifier())
        .paddingSymmetric(vertical: 14)
        .border(Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.18)))),
  );
  return DVBox.list(
    <Widget>[
      DVText('Dial a code when you have no data').modifier(
        DVModifier().fontSize(wide ? 32 : 26).fontWeight(FontWeight.w800).letterSpacing(-0.5).color(Colors.white).semanticHeading(2),
      ),
      DVText('It works from any RTN line on any phone. You need no app and no data.').modifier(
        DVModifier().fontSize(16).lineHeight(1.5).color(Colors.white.withValues(alpha: 0.8)),
      ),
      DVBox(null, const DVModifier().height(8)),
      if (wide)
        DVBox.wrapLine(<Widget>[for (final (String dial, String meaning) in ussdHelp) code(dial, meaning)], spacing: 24)
      else
        DVBox.list(<Widget>[for (final (String dial, String meaning) in ussdHelp) code(dial, meaning)], spacing: 0),
      DVBox(null, const DVModifier().height(4)),
      DVText('The dial pad in MyRTN runs the same menus.').modifier(
        DVModifier().fontSize(14).color(RtnColors.tealLight),
      ),
    ],
    spacing: 8,
  );
}

/// RTN's bundles, as tickets: size, price, how long it lasts.
@DVFunctionalWidget()
Widget _bundleShelf(BuildContext context) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  final double width = MediaQuery.sizeOf(context).width;
  final double ticket = width < 480 ? (width - 32 - 12) / 2 : 172;
  Widget card(CatalogBundle bundle) => DVBox.list(
    <Widget>[
      DVText(bundle.name).modifier(const DVModifier().fontSize(17).fontWeight(FontWeight.w800)),
      DVText(nairaShort(bundle.price)).modifier(DVModifier().fontSize(22).fontWeight(FontWeight.w800).color(colors.primary)),
      DVText(bundle.validity).modifier(DVModifier().fontSize(13).color(colors.onSurfaceVariant)),
      if (bundle.offer.isNotEmpty)
        DVText(bundle.offer).modifier(
          DVModifier()
              .paddingSymmetric(horizontal: 10, vertical: 4)
              .rounded(999)
              .backgroundColor(colors.secondary.withValues(alpha: 0.14))
              .color(colors.secondary)
              .fontSize(12)
              .fontWeight(FontWeight.w700),
        ),
    ],
    spacing: 4,
    crossAlign: DVCrossAlign.start,
    modifier: DVModifier()
        .width(ticket)
        .padding(16)
        .rounded(18)
        .backgroundColor(dark ? const Color(0xFF151D1D) : Colors.white)
        .border(
          Border.all(
            color: bundle.offer == 'Best value' ? colors.secondary : colors.outlineVariant.withValues(alpha: 0.6),
            width: bundle.offer == 'Best value' ? 2 : 1,
          ),
        ),
  );
  return DVBox.list(
    <Widget>[
      DVText('Data bundles').modifier(
        DVModifier().fontSize(width < 600 ? 26 : 32).fontWeight(FontWeight.w800).letterSpacing(-0.5).semanticHeading(2),
      ),
      DVText('Bundles last from 1 to 30 days. Buy one for yourself or for another RTN line.').modifier(
        DVModifier().fontSize(16).lineHeight(1.5).color(colors.onSurfaceVariant),
      ),
      DVBox(null, const DVModifier().height(8)),
      DVBox.wrapLine(<Widget>[for (final CatalogBundle bundle in catalogBundles) card(bundle)], spacing: 12),
    ],
    spacing: 8,
    crossAlign: DVCrossAlign.start,
  );
}

/// The rest of what MyRTN does for a line, as a ruled list.
@DVFunctionalWidget()
Widget _lineServices(BuildContext context) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  final double width = MediaQuery.sizeOf(context).width;
  final bool wide = width >= 760;
  Widget row((IconData, String, String) service) => DVBox.row(
    <Widget>[
      Icon(service.$1, color: colors.secondary, size: 24),
      Expanded(
        child: DVBox.list(<Widget>[
          DVText(service.$2).modifier(const DVModifier().fontSize(17).fontWeight(FontWeight.w800).semanticHeading(3)),
          DVText(service.$3).modifier(DVModifier().fontSize(15).lineHeight(1.45).color(colors.onSurfaceVariant)),
        ], spacing: 2),
      ),
    ],
    spacing: 14,
    crossAlign: DVCrossAlign.start,
    modifier: (wide ? const DVModifier().width(340) : const DVModifier())
        .paddingSymmetric(vertical: 16)
        .border(Border(top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)))),
  );
  return DVBox.list(
    <Widget>[
      DVText('More you can do on your line').modifier(
        DVModifier().fontSize(width < 600 ? 26 : 32).fontWeight(FontWeight.w800).letterSpacing(-0.5).semanticHeading(2),
      ),
      DVBox(null, const DVModifier().height(8)),
      if (wide)
        DVBox.wrapLine(<Widget>[for (final (IconData, String, String) service in lineServices) row(service)], spacing: 32)
      else
        DVBox.list(<Widget>[for (final (IconData, String, String) service in lineServices) row(service)], spacing: 0),
    ],
    spacing: 8,
  );
}
