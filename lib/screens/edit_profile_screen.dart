import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'register_screen.dart' show BloodGroupPicker;

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late String _group;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AppState>().user!;
    _name = TextEditingController(text: u.name);
    _phone = TextEditingController(text: u.phone);
    _group = u.bloodGroup;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await context
        .read<AppState>()
        .updateProfile(name: _name.text, phone: _phone.text, bloodGroup: _group);
    if (!mounted) return;
    Navigator.pop(context);
    showSnack(context, 'Profile updated');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: Text('Edit Profile', style: HText.headlineSm),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HC.margin),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 8),
                HemovaField(
                  label: 'Full name',
                  hint: 'Your name',
                  icon: Icons.badge_outlined,
                  controller: _name,
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Enter your name' : null,
                ),
                const SizedBox(height: HC.gap),
                HemovaField(
                  label: 'Mobile number',
                  hint: '+91 98765 43210',
                  icon: Icons.phone_iphone,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v ?? '').replaceAll(RegExp(r'\D'), '').length >= 10
                      ? null
                      : 'Enter a valid mobile number',
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text('BLOOD GROUP',
                      style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
                ),
                BloodGroupPicker(value: _group, onChanged: (g) => setState(() => _group = g)),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                      label: 'Save changes', loading: _busy, radius: 16, onPressed: _save),
                ),
              ]),
            ),
          ),
        ),
      );
}
