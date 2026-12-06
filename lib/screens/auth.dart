import 'package:flutter/material.dart';
import '../kit/kit.dart';
import 'shell.dart';

class AdminLogin extends StatefulWidget {
  const AdminLogin({super.key});
  @override
  State<AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<AdminLogin> {
  bool hide = true, remember = true, loading = false;

  void login() {
    setState(() => loading = true);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() => loading = false);
      go(context, const TwoFactor());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        Container(
          height: 320,
          decoration: const BoxDecoration(gradient: Z.gradDark, borderRadius: BorderRadius.vertical(bottom: Radius.circular(44))),
        ),
        SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(22, 14, 22, 24), children: [
            Row(children: [
              Image.asset(Img.iconAdmin, width: 42),
              const SizedBox(width: 10),
              Text('Zingo Admin', style: Z.h(18, color: Colors.white)),
              const Spacer(),
              const Tag('SECURE', color: Z.ink, bg: Z.lime, icon: Icons.lock_rounded),
            ]),
            const SizedBox(height: 26),
            Reveal(child: Text('Welcome back,\ncommander 👋', style: Z.h(32, color: Colors.white, w: FontWeight.w900))),
            const SizedBox(height: 8),
            Reveal(delay: 100, child: Text('Manage orders, riders, restaurants and payouts in one place.', style: Z.t(14, color: Colors.white60))),
            const SizedBox(height: 26),
            Reveal(
              delay: 180,
              child: Box(
                padding: const EdgeInsets.all(20),
                radius: 30,
                shadow: Z.shadow(.12, 30, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const ZField(label: 'Work email', hint: 'israr@zingo.app', icon: Icons.alternate_email_rounded, keyboard: TextInputType.emailAddress),
                  const SizedBox(height: 14),
                  ZField(
                    label: 'Password',
                    hint: '••••••••••',
                    icon: Icons.key_rounded,
                    obscure: hide,
                    suffix: IconButton(onPressed: () => setState(() => hide = !hide), icon: Icon(hide ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: Z.sub)),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    Checkbox(value: remember, activeColor: Z.ink, onChanged: (v) => setState(() => remember = v ?? false)),
                    Text('Keep me signed in', style: Z.t(13)),
                    const Spacer(),
                    TextButton(onPressed: () => toast(context, 'Reset link sent to your email', icon: Icons.mail_rounded), child: Text('Forgot?', style: Z.h(13, color: Z.greenDeep))),
                  ]),
                  const SizedBox(height: 8),
                  loading
                      ? Container(height: 58, decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(20)), child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Z.lime))))
                      : Btn(label: 'Sign in', dark: true, icon: Icons.login_rounded, onTap: login),
                  const SizedBox(height: 12),
                  GhostBtn(label: 'Continue with company SSO', icon: Icons.business_rounded, small: false, onTap: login),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            Row(children: [
              const Icon(Icons.shield_rounded, size: 16, color: Z.sub),
              const SizedBox(width: 6),
              Expanded(child: Text('Protected by 2-step verification · All actions are logged', style: Z.t(12))),
            ]),
            const SizedBox(height: 14),
            Center(child: Text.rich(TextSpan(text: 'Developed by ', style: Z.t(12), children: [TextSpan(text: 'Israr', style: Z.h(12))]))),
          ]),
        ),
      ]),
    );
  }
}

class TwoFactor extends StatefulWidget {
  const TwoFactor({super.key});
  @override
  State<TwoFactor> createState() => _TwoFactorState();
}

class _TwoFactorState extends State<TwoFactor> {
  String code = '';
  bool ok = false;

  void key(String k) {
    if (ok) return;
    setState(() {
      if (k == '<') {
        if (code.isNotEmpty) code = code.substring(0, code.length - 1);
      } else if (code.length < 6) {
        code += k;
      }
    });
    if (code.length == 6) {
      setState(() => ok = true);
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) goRoot(context, const AdminShell());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('2-step verification', sub: 'Enter the code from your authenticator'),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: ok
                ? Container(key: const ValueKey(1), width: 110, height: 110, decoration: BoxDecoration(color: Z.green, shape: BoxShape.circle, boxShadow: Z.glow(Z.green, .4)), child: const Icon(Icons.check_rounded, color: Colors.white, size: 60))
                : Floaty(key: const ValueKey(0), child: Image.asset(Img.adShield, height: 110)),
          ),
          const SizedBox(height: 22),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 6; i++) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 44,
                height: 54,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: i < code.length ? Z.ink : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: i == code.length ? Z.lime : Z.line, width: 2),
                ),
                child: Center(child: Text(i < code.length ? code[i] : '', style: Z.h(22, color: Z.lime))),
              ),
              if (i == 2) const SizedBox(width: 8),
            ],
          ]),
          const SizedBox(height: 14),
          Text(ok ? 'Verified — opening console…' : 'Code refreshes every 30 seconds', style: Z.t(13, color: ok ? Z.greenDeep : Z.sub, w: FontWeight.w700)),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 0, 26, 20),
            child: GridView.count(padding: EdgeInsets.zero, 
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.9,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '<'])
                  k.isEmpty
                      ? const SizedBox()
                      : Tap(
                          onTap: () => key(k),
                          child: Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                            child: Center(child: k == '<' ? const Icon(Icons.backspace_outlined) : Text(k, style: Z.h(24))),
                          ),
                        ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
