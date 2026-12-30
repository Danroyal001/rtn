// Signing in: a number, then the code the SMS centre sent to it.
import 'package:material_ui/material_ui.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/account.dart';
import '../services/money.dart';
import '../services/remote.dart';
import '../services/wire.dart';
import '../styles/theme.dart';

@DVFunctionalWidget()
Widget _signInScreen(BuildContext context) {
  final DVSignal<String> number = context.signal('');
  final DVSignal<String> code = context.signal('');
  final DVSignal<CodeSent?> sent = context.signal<CodeSent?>(null);
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> problem = context.signal('');
  final ColorScheme colors = Theme.of(context).colorScheme;

  Future<void> sendCode() async {
    problem.value = '';
    if (internationalNumber(number.read()) == null) {
      problem.value = 'Enter your RTN number, like 0999 000 0001.';
      return;
    }
    busy.value = true;
    final Reply<CodeSent> reply = await ask(
      () => sendSignInCode(msisdn: number.read(), fromJson: Reply.of(CodeSent.fromJson)),
    );
    busy.value = false;
    if (reply.ok) {
      sent.value = reply.result;
    } else {
      problem.value = reply.message;
    }
  }

  Future<void> verify() async {
    final CodeSent? waiting = sent.read();
    if (waiting == null) return;
    problem.value = '';
    busy.value = true;
    final Reply<SignedIn> who = await signInWithCode(waiting.msisdn, code.read().trim());
    busy.value = false;
    if (who.ok) {
      DV.Navigation.navigate(DVRoutes.my);
    } else {
      problem.value = who.message;
    }
  }

  final CodeSent? waiting = sent.value;
  final double width = MediaQuery.sizeOf(context).width;
  final bool wide = width >= 880;
  final List<Widget> form = <Widget>[
    if (!wide) DVBox(DVBox.image(DVAsset.icon, alt: 'RTN logo', width: 56, height: 56), const DVModifier().align(Alignment.centerLeft)),
    const PageTitle('Sign in to MyRTN', subtitle: 'Check your balance and data, buy bundles and recharge your RTN line.'),
    Panel(<Widget>[
      if (waiting == null) ...<Widget>[
        Field(
          'Your RTN number',
          hint: '0999 000 0001',
          helper: 'We text a 6-digit code to this number.',
          value: number.read(),
          onChanged: (String v) => number.value = v,
          onSubmitted: sendCode,
        ),
        ActionButton(
          'Send me a code',
          tooltip: 'Send a sign-in code by SMS to this number',
          busy: busy.value,
          onPressed: sendCode,
        ),
      ] else ...<Widget>[
        DVText('We sent a code to ${localNumber(waiting.msisdn)}. It works for 5 minutes.')
            .modifier(const DVModifier().color(colors.onSurfaceVariant)),
        if (waiting.demoCode.isNotEmpty)
          Notice('Demo network: the SMS says your code is ${waiting.demoCode}.', tone: 'info'),
        Field(
          'Sign-in code',
          hint: '6 digits',
          value: code.read(),
          onChanged: (String v) => code.value = v,
          onSubmitted: verify,
        ),
        ActionButton('Sign in', tooltip: 'Check the code and sign in', busy: busy.value, onPressed: verify),
        DVBox.wrapLine(<Widget>[
          ActionButton(
            'Use another number',
            tooltip: 'Go back and type a different number',
            primary: false,
            onPressed: () {
              sent.value = null;
              code.value = '';
              problem.value = '';
            },
          ),
          ActionButton(
            'Send a new code',
            tooltip: 'Send another code to the same number',
            primary: false,
            onPressed: sendCode,
          ),
        ], spacing: 8),
      ],
      if (problem.value.isNotEmpty) Notice(problem.value),
    ]),
    const DVText('You sign in with your number only. There is no password. RTN will never ask you for your code.')
        .modifier(const DVModifier().fontSize(13).color(colors.onSurfaceVariant)),
  ];
  final Widget formColumn = DVBox.list(form, spacing: 16, crossAlign: DVCrossAlign.stretch);
  final double gutter = width < 480 ? 16 : 32;
  return DVBox.scrollableList(<Widget>[
    DVBox(
      DVBox(
        wide
            ? DVBox.row(<Widget>[
                const Expanded(child: SmsFromRtn()),
                DVBox(null, const DVModifier().width(56)),
                DVBox(formColumn, const DVModifier().width(440)),
              ], crossAlign: DVCrossAlign.center)
            : DVBox.list(<Widget>[formColumn, const SmsFromRtn()], spacing: 28),
        const DVModifier().maxWidth(wide ? 1040 : 460).centered(),
      ),
      DVModifier()
          .minHeight(MediaQuery.sizeOf(context).height - 64)
          .paddingOnly(left: gutter, right: gutter, top: wide ? 64 : 20, bottom: 40)
          .gradient(
            RadialGradient(
              center: const Alignment(-0.7, -1.2),
              radius: 1.4,
              colors: <Color>[RtnColors.teal.withValues(alpha: 0.22), colors.surface],
            ),
          ),
    ),
  ]);
}

/// Beside the form: the SMS RTN sends, as a phone shows it, and how the demo
/// network signs people in. The same teal world as the front page.
@DVFunctionalWidget()
Widget _smsFromRtn(BuildContext context) {
  final ColorScheme colors = Theme.of(context).colorScheme;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  final bool wide = MediaQuery.sizeOf(context).width >= 880;
  return DVBox.list(
    <Widget>[
      if (wide) DVBox.image(DVAsset.icon, alt: 'RTN logo', width: 64, height: 64),
      if (wide)
        DVText('No password needed.').modifier(
          const DVModifier().fontSize(38).lineHeight(1.1).letterSpacing(-0.8).fontWeight(FontWeight.w800),
        ),
      DVBox.list(
        <Widget>[
          DVBox.row(<Widget>[
            Icon(Icons.sms_outlined, size: 16, color: RtnColors.tealLight),
            Expanded(
              child: DVText('RTN · now').modifier(
                DVModifier().fontSize(12).letterSpacing(0.6).fontWeight(FontWeight.w700).color(Colors.white.withValues(alpha: 0.8)),
              ),
            ),
          ], spacing: 8),
          DVText('Your MyRTN code is ••••••. It works for 5 minutes. RTN will never ask you for this code.').modifier(
            const DVModifier().fontSize(16).lineHeight(1.45).color(Colors.white),
          ),
        ],
        spacing: 8,
        modifier: DVModifier()
            .padding(18)
            .maxWidth(420)
            .rounded(22)
            .backgroundColor(dark ? RtnColors.tealDeep : RtnColors.teal)
            .border(Border.all(color: RtnColors.tealLight.withValues(alpha: 0.35))),
      ),
      DVText(
        'This is a demo network. Sign in as any line from 0999 000 0001 to 0999 000 0050. No real SMS is sent, '
        'so the code shows on this page.',
      ).modifier(DVModifier().fontSize(14).lineHeight(1.5).color(colors.onSurfaceVariant)),
      const TextLink(DVRoutes.index, 'What MyRTN does', tooltip: 'Back to the MyRTN front page'),
    ],
    spacing: 16,
    crossAlign: DVCrossAlign.start,
  );
}
