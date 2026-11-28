import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _phone = TextEditingController();
  final _pw = TextEditingController();
  String _group = 'O+';
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _id, _phone, _pw]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final err = await context.read<AppState>().register(
        name: _name.text,
        identifier: _id.text,
        phone: _phone.text,
        bloodGroup: _group,
        password: _pw.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      showSnack(context, err);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Text('Create account', style: HText.headlineSm),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(HC.margin),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Become a donor', style: HText.headlineLgMobile),
              const SizedBox(height: 4),
              Text('Join the community and help save lives near you.',
                  style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
              const SizedBox(height: 24),
              HemovaField(
                label: 'Full name',
                hint: 'Your name',
                icon: Icons.badge_outlined,
                controller: _name,
                action: TextInputAction.next,
                validator: (v) =>
                    (v == null || v.trim().length < 2) ? 'Enter your name' : null,
              ),
              const SizedBox(height: HC.gap),
              HemovaField(
                label: 'Email',
                hint: 'you@example.com',
                icon: Icons.mail_outline,
                controller: _id,
                keyboardType: TextInputType.emailAddress,
                action: TextInputAction.next,
                validator: (v) {
                  final s = v?.trim() ?? '';
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)
                      ? null
                      : 'Enter a valid email';
                },
              ),
              const SizedBox(height: HC.gap),
              HemovaField(
                label: 'Mobile number',
                hint: '+91 98765 43210',
                icon: Icons.phone_iphone,
                controller: _phone,
                keyboardType: TextInputType.phone,
                action: TextInputAction.next,
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                  return digits.length >= 10 ? null : 'Enter a valid mobile number';
                },
              ),
              const SizedBox(height: HC.gap),
              HemovaField(
                label: 'Password',
                hint: 'At least 6 characters',
                icon: Icons.lock_outline,
                controller: _pw,
                obscure: _hide,
                validator: (v) =>
                    (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
                suffix: IconButton(
                  icon: Icon(
                      _hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: HC.tertiaryContainer),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text('BLOOD GROUP',
                    style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
              ),
              BloodGroupPicker(
                  value: _group, onChanged: (g) => setState(() => _group = g)),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                    label: 'Create account',
                    loading: _busy,
                    radius: 16,
                    onPressed: _submit),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Chip row for picking a blood group (selected = inverted to primary red).
class BloodGroupPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const BloodGroupPicker({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final g in bloodGroups)
            ChoiceChip(
              label: Text(g),
              selected: g == value,
              onSelected: (_) => onChanged(g),
              showCheckmark: false,
              labelStyle: HText.labelSm.copyWith(
                  color: g == value ? Colors.white : HC.onSurface,
                  fontWeight: FontWeight.w600),
              selectedColor: HC.primary,
              backgroundColor: HC.surfaceContainer,
              side: BorderSide(
                  color: g == value ? HC.primary : HC.outlineVariant.withOpacity(0.3)),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
        ],
      );
}
