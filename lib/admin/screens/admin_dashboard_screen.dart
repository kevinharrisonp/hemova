import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/app_state.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../admin_state.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset donor data?'),
        content: const Text(
            'This will replace all donors with the original sample data. '
            'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                Text('Reset', style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AdminState>().resetToSampleData();
      if (context.mounted) showSnack(context, 'Donor data reset to sample.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();
    final byGroup = admin.donorsByBloodGroup;
    final maxCount =
        byGroup.values.isEmpty ? 1 : byGroup.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: HC.primary,
        surfaceTintColor: Colors.transparent,
        title: Text('Admin Dashboard',
            style: HText.headlineSm.copyWith(color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await context.read<AdminState>().setAdminSession(false);
              if (context.mounted) {
                await context.read<AppState>().logout();
              }
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HC.margin),
        children: [
          // ── Stat cards ──────────────────────────────────────────────
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _StatCard('Total Donors', admin.totalDonors.toString(),
                  Icons.water_drop_outlined, HC.primary),
              _StatCard('Available', admin.availableDonors.toString(),
                  Icons.check_circle_outline, HC.success),
              _StatCard('Registered Users', admin.totalUsers.toString(),
                  Icons.people_outline, const Color(0xFF0077B6)),
              _StatCard('Total Donations', admin.totalDonations.toString(),
                  Icons.volunteer_activism_outlined, HC.onSurfaceVariant),
            ],
          ),

          const SizedBox(height: 24),

          // ── Bar chart ───────────────────────────────────────────────
          CardBox(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Donors by Blood Group', style: HText.headlineSm),
                const SizedBox(height: 20),
                for (final entry in byGroup.entries) ...[
                  _BarRow(
                    group: entry.key,
                    count: entry.value,
                    maxCount: maxCount == 0 ? 1 : maxCount,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Reset button ─────────────────────────────────────────────
          OutlinedButton.icon(
            icon: const Icon(Icons.restart_alt, color: HC.error),
            label: Text('Reset donors to sample data',
                style: HText.labelLg.copyWith(color: HC.error)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              side: const BorderSide(color: HC.error),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => _confirmReset(context),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) => CardBox(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 28),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: HText.headlineMd.copyWith(color: color)),
                Text(label,
                    style: HText.labelSm.copyWith(
                        color: HC.onSurfaceVariant,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      );
}

class _BarRow extends StatelessWidget {
  final String group;
  final int count, maxCount;
  const _BarRow(
      {required this.group, required this.count, required this.maxCount});

  @override
  Widget build(BuildContext context) {
    final frac = count / maxCount;
    return Row(children: [
      SizedBox(
          width: 36,
          child: Text(group,
              style: HText.labelSm.copyWith(fontWeight: FontWeight.w700))),
      const SizedBox(width: 8),
      Expanded(
        child: LayoutBuilder(builder: (_, constraints) {
          return Stack(children: [
            Container(
              height: 20,
              decoration: BoxDecoration(
                  color: HC.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(4)),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: 20,
              width: constraints.maxWidth * frac.clamp(0.0, 1.0),
              decoration: BoxDecoration(
                  color: HC.primary.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(4)),
            ),
          ]);
        }),
      ),
      const SizedBox(width: 8),
      SizedBox(
          width: 24,
          child: Text('$count',
              style: HText.labelSm.copyWith(color: HC.onSurfaceVariant))),
    ]);
  }
}
