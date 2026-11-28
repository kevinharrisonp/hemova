import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _addDonation(BuildContext context) async {
    final place = TextEditingController();
    var type = 'Whole Blood';
    var date = DateTime.now();
    final fmt = DateFormat('dd MMM yyyy');
    final result = await showDialog<DonationRecord>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Log a donation', style: HText.headlineSm),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: place,
              decoration: const InputDecoration(labelText: 'Hospital / camp'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const ['Whole Blood', 'Platelets', 'Plasma']
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setD(() => type = v ?? type),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(fmt.format(date)),
              trailing: const Icon(Icons.calendar_today, color: HC.primary),
              onTap: () async {
                final p = await showDatePicker(
                  context: ctx,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (p != null) setD(() => date = p);
              },
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (place.text.trim().isEmpty) return;
                Navigator.pop(ctx, DonationRecord(date, place.text.trim(), type));
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    place.dispose();
    if (result != null && context.mounted) {
      await context.read<AppState>().addDonation(result);
      if (context.mounted) showSnack(context, 'Donation logged. Thank you!');
    }
  }

  Future<void> _pickPhoto(BuildContext context) async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: HC.error),
            title: Text('Remove photo',
                style: TextStyle(color: HC.error)),
            onTap: () async {
              Navigator.pop(ctx);
              await context.read<AppState>().updateAvatar(null);
              if (context.mounted) showSnack(context, 'Photo removed.');
            },
          ),
        ]),
      ),
    );
    if (source == null || !context.mounted) return;
    final file = await picker.pickImage(source: source, imageQuality: 80);
    if (file == null || !context.mounted) return;
    await context.read<AppState>().updateAvatar(file.path);
    if (context.mounted) showSnack(context, 'Profile photo updated.');
  }

  Future<void> _schedule(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
        context: context, initialTime: const TimeOfDay(hour: 10, minute: 0));
    if (time == null || !context.mounted) return;
    showSnack(context,
        'Appointment requested for ${DateFormat('dd MMM').format(date)} at ${time.format(context)}');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final u = s.user!;
    final fmt = DateFormat('dd MMM yyyy');
    final shortFmt = DateFormat('MMM dd, yyyy');
    final sorted = u.history.toList()..sort((a, b) => b.date.compareTo(a.date));
    final eligible = u.eligible;

    return Scaffold(
      appBar: HemovaTopBar(onBell: () => showSnack(context, 'No new notifications')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(HC.margin, 0, HC.margin, 32),
        children: [
          const SizedBox(height: 32),
          Center(
            child: GestureDetector(
              onTap: () => _pickPhoto(context),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                    BoxShadow(color: HC.primaryContainer.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 8)),
                  ]),
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor: HC.primaryFixed,
                    backgroundImage: u.avatarPath != null
                        ? FileImage(File(u.avatarPath!))
                        : const AssetImage('assets/images/headshot.png') as ImageProvider,
                  ),
                ),
                // Camera badge
                Positioned(
                  right: -4,
                  bottom: 32,
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: HC.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                  ),
                ),
                Positioned(
                  right: -8,
                  bottom: -8,
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: HC.primary, shape: BoxShape.circle, boxShadow: [
                      BoxShadow(color: HC.primaryContainer.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 4)),
                    ]),
                    child: Text(u.bloodGroup, style: HText.headlineSm.copyWith(color: Colors.white, fontSize: 17)),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          Center(child: Text(u.name, style: HText.headlineLgMobile)),
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: HC.surfaceContainerLow, borderRadius: BorderRadius.circular(99)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.phone_iphone, size: 18, color: HC.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(u.phone, style: HText.bodyMd.copyWith(color: HC.onSurfaceVariant)),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          // Eligibility
          CardBox(
            radius: 12,
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('My Eligibility', style: HText.headlineSm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                      color: (eligible ? HC.success : HC.onSurfaceVariant).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(99)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(eligible ? Icons.check_circle : Icons.schedule,
                        size: 16, color: eligible ? HC.secondary : HC.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(eligible ? 'Eligible' : 'Not yet',
                        style: HText.labelSm.copyWith(
                            color: eligible ? HC.secondary : HC.onSurfaceVariant)),
                  ]),
                ),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: HC.surface, borderRadius: BorderRadius.circular(8)),
                child: IntrinsicHeight(
                  child: Row(children: [
                    Expanded(child: _Stat('Last Donation', u.lastDonation == null ? '—' : fmt.format(u.lastDonation!))),
                    const VerticalDivider(width: 24, color: HC.surfaceContainerHighest),
                    Expanded(
                      child: _Stat('Next Eligible',
                          eligible ? 'Ready Now' : fmt.format(u.nextEligible!),
                          highlight: true),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: 'Schedule Appointment',
                  icon: Icons.event_available,
                  radius: 8,
                  onPressed: eligible
                      ? () => _schedule(context)
                      : () => showSnack(context,
                          'You can donate again from ${fmt.format(u.nextEligible!)}'),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          // History
          CardBox(
            radius: 12,
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('My Donation History', style: HText.headlineSm),
                IconButton(
                  tooltip: 'Log a donation',
                  onPressed: () => _addDonation(context),
                  icon: const Icon(Icons.add_circle_outline, color: HC.primary),
                ),
              ]),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: HC.primaryFixed.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: HC.primary, shape: BoxShape.circle),
                    child: Text('${u.history.length}',
                        style: HText.headlineMd.copyWith(color: Colors.white)),
                  ),
                  const SizedBox(width: 16),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Total Donations', style: HText.labelLg),
                    Text('approx. ${u.litres.toStringAsFixed(1)} Liters donated',
                        style: HText.bodySm.copyWith(color: HC.primary)),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              if (sorted.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('No donations logged yet. Tap + to add your first.',
                      style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
                )
              else
                for (var i = 0; i < sorted.length; i++) ...[
                  if (i > 0) const Divider(height: 24, color: HC.surfaceContainerHighest),
                  Row(children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(color: HC.surfaceContainerHigh, shape: BoxShape.circle),
                      child: const Icon(Icons.water_drop_outlined, size: 20, color: HC.onSurfaceVariant),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(sorted[i].place,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HText.labelLg),
                        Text(sorted[i].type,
                            style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
                      ]),
                    ),
                    Text(shortFmt.format(sorted[i].date),
                        style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
                  ]),
                ],
            ]),
          ),
          const SizedBox(height: 24),
          // Actions
          Container(
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: HC.cardShadow),
            child: Column(children: [
              _ActionRow(
                icon: Icons.manage_accounts_outlined,
                label: 'Edit Profile',
                trailing: const Icon(Icons.chevron_right, color: HC.onSurfaceVariant),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EditProfileScreen())),
              ),
              const Divider(height: 1, color: HC.surfaceContainerHighest),
              _ActionRow(
                icon: Icons.logout,
                label: 'Logout',
                danger: true,
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Log out?'),
                      content: const Text('You will need to sign in again.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Logout', style: TextStyle(color: HC.error))),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    await context.read<AppState>().logout();
                  }
                },
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final bool highlight;
  const _Stat(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(value,
              style: HText.bodyMd.copyWith(
                  color: highlight ? HC.primary : HC.onSurface,
                  fontWeight: highlight ? FontWeight.w600 : FontWeight.w400)),
        ],
      );
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final bool danger;
  final VoidCallback onTap;
  const _ActionRow(
      {required this.icon, required this.label, required this.onTap, this.trailing, this.danger = false});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: danger ? HC.errorContainer.withOpacity(0.5) : HC.surfaceContainer,
                  shape: BoxShape.circle),
              child: Icon(icon, size: 20, color: danger ? const Color(0xFF93000A) : HC.onSurfaceVariant),
            ),
            const SizedBox(width: 16),
            Expanded(
                child: Text(label,
                    style: HText.labelLg.copyWith(color: danger ? HC.error : HC.onSurface))),
            if (trailing != null) trailing!,
          ]),
        ),
      );
}
