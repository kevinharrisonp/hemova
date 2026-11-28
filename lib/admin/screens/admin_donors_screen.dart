import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../admin_state.dart';

class AdminDonorsScreen extends StatefulWidget {
  const AdminDonorsScreen({super.key});
  @override
  State<AdminDonorsScreen> createState() => _AdminDonorsScreenState();
}

class _AdminDonorsScreenState extends State<AdminDonorsScreen> {
  String _query = '';

  Future<void> _openForm({Donor? donor}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => DonorFormScreen(donor: donor),
          fullscreenDialog: true),
    );
  }

  Future<void> _delete(BuildContext context, Donor donor) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete donor?'),
        content: Text('Remove "${donor.displayName}" permanently?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete',
                style:
                    TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AdminState>().deleteDonor(donor.id);
      if (context.mounted) showSnack(context, 'Donor deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();
    final q = _query.trim().toLowerCase();
    final donors = admin.donors.where((d) {
      if (q.isEmpty) return true;
      return '${d.displayName} ${d.bloodGroup} ${d.location}'
          .toLowerCase()
          .contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: HC.primary,
        surfaceTintColor: Colors.transparent,
        title: Text('Donors (${admin.donors.length})',
            style: HText.headlineSm.copyWith(color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'Add donor',
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _openForm(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(HC.margin),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              style: HText.bodyMd,
              decoration: InputDecoration(
                hintText: 'Search donors…',
                hintStyle:
                    HText.bodyMd.copyWith(color: HC.onSurfaceVariant),
                prefixIcon: const Icon(Icons.search, color: HC.onSurfaceVariant),
                filled: true,
                fillColor: HC.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          if (donors.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.search_off,
                        size: 48, color: HC.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text('No donors found',
                        style: HText.bodyMd
                            .copyWith(color: HC.onSurfaceVariant)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    HC.margin, 0, HC.margin, 24),
                itemCount: donors.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                itemBuilder: (_, i) => _AdminDonorTile(
                  donor: donors[i],
                  onEdit: () => _openForm(donor: donors[i]),
                  onDelete: () => _delete(context, donors[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AdminDonorTile extends StatelessWidget {
  final Donor donor;
  final VoidCallback onEdit, onDelete;
  const _AdminDonorTile(
      {required this.donor, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final available = donor.status == DonorStatus.available;
    return CardBox(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        DonorAvatar(donor: donor, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(donor.displayName,
                style: HText.bodyMd
                    .copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(
                '${donor.location} · ${donor.distanceKm.toStringAsFixed(1)} km',
                style:
                    HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
            const SizedBox(height: 4),
            Wrap(spacing: 6, children: [
              StatusPill(
                available ? 'Available' : 'Donated',
                color: available ? HC.success : HC.onSurfaceVariant,
                bg: available
                    ? HC.success.withOpacity(0.1)
                    : HC.surfaceContainerHighest,
              ),
              if (donor.phone.isNotEmpty)
                StatusPill(donor.phone,
                    color: HC.onSurfaceVariant,
                    bg: HC.surfaceContainerHighest),
            ]),
          ]),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          // Quick status toggle
          Tooltip(
            message:
                available ? 'Mark Recently Donated' : 'Mark Available',
            child: GestureDetector(
              onTap: () =>
                  context.read<AdminState>().toggleDonorStatus(donor.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 36,
                height: 20,
                decoration: BoxDecoration(
                  color: available
                      ? HC.success.withOpacity(0.2)
                      : HC.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: available ? HC.success : HC.outlineVariant),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  alignment: available
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: available ? HC.success : HC.onSurfaceVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(
              onTap: onEdit,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: HC.primary.withOpacity(0.08),
                    shape: BoxShape.circle),
                child: const Icon(Icons.edit_outlined,
                    size: 16, color: HC.primary),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onDelete,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: HC.errorContainer.withOpacity(0.5),
                    shape: BoxShape.circle),
                child: const Icon(Icons.delete_outline,
                    size: 16, color: HC.error),
              ),
            ),
          ]),
        ]),
      ]),
    );
  }
}

// ─────────────────────────── Donor Form ──────────────────────────────────────

class DonorFormScreen extends StatefulWidget {
  final Donor? donor; // null = new donor
  const DonorFormScreen({super.key, this.donor});
  @override
  State<DonorFormScreen> createState() => _DonorFormScreenState();
}

class _DonorFormScreenState extends State<DonorFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _location;
  late final TextEditingController _availability;
  late final TextEditingController _phone;
  late final TextEditingController _distanceKm;
  late String _bloodGroup;
  late bool _available;
  late bool _anonymous;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final d = widget.donor;
    _name = TextEditingController(text: d?.name ?? '');
    _age = TextEditingController(text: d?.age.toString() ?? '');
    _location = TextEditingController(text: d?.location ?? '');
    _availability = TextEditingController(text: d?.availability ?? 'Weekends');
    _phone = TextEditingController(text: d?.phone ?? '');
    _distanceKm =
        TextEditingController(text: d?.distanceKm.toStringAsFixed(1) ?? '1.0');
    _bloodGroup = d?.bloodGroup ?? 'O+';
    _available = d == null || d.status == DonorStatus.available;
    _anonymous = d?.anonymous ?? false;
  }

  @override
  void dispose() {
    for (final c in [
      _name, _age, _location, _availability, _phone, _distanceKm
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);

    final admin = context.read<AdminState>();
    final existing = widget.donor;

    final donor = Donor(
      id: existing?.id ?? 'd${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      bloodGroup: _bloodGroup,
      distanceKm: double.tryParse(_distanceKm.text) ?? 1.0,
      age: int.tryParse(_age.text) ?? 25,
      location: _location.text.trim(),
      availability: _availability.text.trim(),
      phone: _anonymous ? '' : _phone.text.trim(),
      anonymous: _anonymous,
      eligible: true,
      status: _available ? DonorStatus.available : DonorStatus.recentlyDonated,
      lat: existing?.lat ?? (12.9352 + (Random().nextDouble() - 0.5) * 0.05),
      lng: existing?.lng ?? (77.6245 + (Random().nextDouble() - 0.5) * 0.05),
      history: existing?.history ?? const [],
    );

    if (existing == null) {
      await admin.addDonor(donor);
    } else {
      await admin.updateDonor(donor);
    }

    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.pop(context);
    showSnack(context,
        existing == null ? 'Donor added successfully.' : 'Donor updated.');
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.donor != null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: HC.primary,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(isEdit ? 'Edit Donor' : 'Add Donor',
            style: HText.headlineSm.copyWith(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(HC.margin),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HemovaField(
                  label: 'Full Name',
                  hint: 'Donor name',
                  icon: Icons.person_outline,
                  controller: _name,
                  action: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Enter a valid name'
                      : null,
                ),
                const SizedBox(height: HC.gap),
                Row(children: [
                  Expanded(
                    child: HemovaField(
                      label: 'Age',
                      hint: '18–65',
                      icon: Icons.cake_outlined,
                      controller: _age,
                      keyboardType: TextInputType.number,
                      action: TextInputAction.next,
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 18 || n > 65) {
                          return 'Age must be 18–65';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: HC.gap),
                  Expanded(
                    child: HemovaField(
                      label: 'Distance (km)',
                      hint: '0–50',
                      icon: Icons.near_me_outlined,
                      controller: _distanceKm,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      action: TextInputAction.next,
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n < 0 || n > 50) {
                          return '0–50 km';
                        }
                        return null;
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: HC.gap),
                HemovaField(
                  label: 'Location',
                  hint: 'e.g. Koramangala',
                  icon: Icons.location_on_outlined,
                  controller: _location,
                  action: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter location' : null,
                ),
                const SizedBox(height: HC.gap),
                HemovaField(
                  label: 'Availability',
                  hint: 'Weekends / Evenings / Anytime',
                  icon: Icons.schedule_outlined,
                  controller: _availability,
                  action: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter availability' : null,
                ),
                const SizedBox(height: HC.gap),
                HemovaField(
                  label: 'Phone',
                  hint: '+91 98765 43210',
                  icon: Icons.phone_outlined,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  action: TextInputAction.done,
                  validator: (v) {
                    if (_anonymous) return null; // allowed when anonymous
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    return digits.length >= 10 ? null : 'Enter a valid phone number';
                  },
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text('BLOOD GROUP',
                      style: HText.labelSm
                          .copyWith(color: HC.onSurfaceVariant)),
                ),
                _BloodGroupChips(
                    value: _bloodGroup,
                    onChanged: (g) => setState(() => _bloodGroup = g)),
                const SizedBox(height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: HC.success,
                  title: Text('Available to donate', style: HText.bodyMd),
                  value: _available,
                  onChanged: (v) => setState(() => _available = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: HC.onSurfaceVariant,
                  title: Text('Show as anonymous', style: HText.bodyMd),
                  value: _anonymous,
                  onChanged: (v) => setState(() => _anonymous = v),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    label: isEdit ? 'Save changes' : 'Add donor',
                    loading: _busy,
                    radius: 16,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BloodGroupChips extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _BloodGroupChips({required this.value, required this.onChanged});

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
                  color: g == value
                      ? HC.primary
                      : HC.outlineVariant.withOpacity(0.3)),
              shape: const StadiumBorder(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
        ],
      );
}
