import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final err = await context.read<AppState>().login(_id.text, _pw.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) showSnack(context, err);
    // On success AppState notifies and the root gate swaps to the main shell.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HC.margin),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 384),
              child: Column(children: [
                Image.asset('assets/images/logo.png', width: 96, height: 96),
                const SizedBox(height: 8),
                Text('HEMOVA',
                    style: HText.bloodDisplay.copyWith(color: HC.primary)),
                Text('Find Blood. Save Lives.',
                    style: HText.bodyLg.copyWith(color: HC.onSurfaceVariant)),
                const SizedBox(height: HC.sectionGap),
                Form(
                  key: _form,
                  child: Column(children: [
                    HemovaField(
                      label: 'Email or Mobile',
                      hint: 'Enter your detail',
                      icon: Icons.person_outline,
                      controller: _id,
                      keyboardType: TextInputType.emailAddress,
                      action: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter your email or mobile number'
                          : null,
                    ),
                    const SizedBox(height: HC.gap),
                    HemovaField(
                      label: 'Password',
                      hint: '••••••••',
                      icon: Icons.lock_outline,
                      controller: _pw,
                      obscure: _hide,
                      action: TextInputAction.done,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Enter your password'
                          : null,
                      suffix: IconButton(
                        icon: Icon(
                            _hide
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: HC.tertiaryContainer),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => showSnack(context,
                            'Password reset isn\'t available yet. Please contact support.'),
                        child: Text('Forgot Password?',
                            style: HText.labelSm.copyWith(color: HC.primary)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                          label: 'Login securely',
                          icon: Icons.arrow_forward,
                          trailingIcon: true,
                          loading: _busy,
                          radius: 16,
                          onPressed: _submit),
                    ),
                  ]),
                ),
                const SizedBox(height: 32),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text("Don't have an account?",
                      style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: Text('Register here',
                        style: HText.labelLg.copyWith(color: HC.primary)),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
