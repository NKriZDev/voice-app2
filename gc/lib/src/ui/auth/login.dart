import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/controller.dart';
import '../../theme/tokens.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final app = ref.watch(appControllerProvider);
    final ctl = ref.read(appControllerProvider.notifier);

    final error = app.authError;

    final card = Container(
      width: 360,
      padding: EdgeInsets.all(t.spacing.lg),
      decoration: BoxDecoration(
        color: t.colors.card,
        border: Border.all(color: t.colors.border, width: 1),
        borderRadius: BorderRadius.circular(t.radius.xxl),
        boxShadow: t.shadow.lg(Colors.black),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: t.colors.accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(Icons.verified_user, color: t.colors.accent, size: 32),
          ),
          const SizedBox(height: 14),
          Text(
            'گرین چت',
            style: TextStyle(
              color: t.colors.accent,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            app.authStep == 1 ? 'ورود با ایمیل' : 'ورود با کد تایید',
            style: TextStyle(color: t.colors.textMuted, fontSize: 13),
          ),
          if (error != null && error.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.colors.danger.withOpacity(0.08),
                borderRadius: BorderRadius.circular(t.radius.lg),
                border: Border.all(color: t.colors.danger.withOpacity(0.25)),
              ),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(color: t.colors.danger, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (app.authStep == 1)
            _EmailStep(
              emailCtrl: _emailCtrl,
              busy: app.isAuthBusy,
              onSubmit: () => ctl.requestOtp(_emailCtrl.text),
            )
          else
            _OtpStep(
              email: app.authEmail ?? _emailCtrl.text.trim(),
              otpCtrl: _otpCtrl,
              busy: app.isAuthBusy,
              onBack: () {
                _otpCtrl.clear();
                ctl.resetAuth();
              },
              onSubmit: () => ctl.verifyOtp(_otpCtrl.text),
            ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: t.colors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(t.spacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailStep extends StatelessWidget {
  const _EmailStep({
    required this.emailCtrl,
    required this.busy,
    required this.onSubmit,
  });

  final TextEditingController emailCtrl;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: emailCtrl,
            enabled: !busy,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              hintText: 'ایمیل (@gmail.com)',
              prefixIcon: const Icon(Icons.mail_outline),
              filled: true,
              fillColor: t.colors.cardAlt,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radius.xl),
                borderSide: BorderSide(color: t.colors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radius.xl),
                borderSide: BorderSide(color: t.colors.border),
              ),
            ),
            onSubmitted: (_) => onSubmit(),
          ),
        ),
        const SizedBox(height: 12),
        _PrimaryButton(
          label: busy ? 'در حال ارسال…' : 'دریافت کد تایید',
          onPressed: busy ? null : onSubmit,
        ),
      ],
    );
  }
}

class _OtpStep extends StatelessWidget {
  const _OtpStep({
    required this.email,
    required this.otpCtrl,
    required this.busy,
    required this.onBack,
    required this.onSubmit,
  });

  final String email;
  final TextEditingController otpCtrl;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  email.isEmpty ? 'کد ارسال شده به ایمیل' : 'کد ارسال شده به $email',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: t.colors.textFaint, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: busy ? null : onBack,
              child: const Text('ویرایش'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: otpCtrl,
            enabled: !busy,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: 'کد 6 رقمی',
              prefixIcon: const Icon(Icons.key_outlined),
              filled: true,
              fillColor: t.colors.cardAlt,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radius.xl),
                borderSide: BorderSide(color: t.colors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radius.xl),
                borderSide: BorderSide(color: t.colors.border),
              ),
            ),
            onSubmitted: (_) => onSubmit(),
          ),
        ),
        const SizedBox(height: 12),
        _PrimaryButton(
          label: busy ? 'در حال بررسی…' : 'ورود به حساب',
          onPressed: busy ? null : onSubmit,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: busy ? null : onBack,
          child: const Text('بازگشت'),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox(
      height: 46,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: t.colors.accent2,
          foregroundColor: Colors.white,
          disabledBackgroundColor: t.colors.cardAlt,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radius.xl)),
          elevation: 0,
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
    );
  }
}
