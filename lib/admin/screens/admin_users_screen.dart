import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../admin_state.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  Future<void> _remove(BuildContext context, UserProfile u) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove user?'),
        content:
            Text('This will permanently remove "${u.name}" (${u.identifier}).'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Remove',
                style:
                    TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AdminState>().removeUser(u.identifier);
      if (context.mounted) showSnack(context, 'User removed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Refresh user list every time this screen becomes visible
    final admin = context.watch<AdminState>();
    final users = admin.userProfiles;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: HC.primary,
        surfaceTintColor: Colors.transparent,
        title: Text('Users (${users.length})',
            style: HText.headlineSm.copyWith(color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => context.read<AdminState>().refreshUsers(),
          )
        ],
      ),
      body: users.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.people_outline,
                      size: 56, color: HC.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No registered users',
                      style:
                          HText.bodyMd.copyWith(color: HC.onSurfaceVariant)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(HC.margin),
              itemCount: users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _UserTile(
                user: users[i],
                onRemove: () => _remove(context, users[i]),
              ),
            ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final UserProfile user;
  final VoidCallback onRemove;
  const _UserTile({required this.user, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM yyyy');
    final eligible = user.eligible;
    final initials = user.name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return CardBox(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        // Avatar
        Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: HC.primaryFixed, shape: BoxShape.circle),
            child: Text(initials.isEmpty ? '?' : initials,
                style: inter(16, FontWeight.w700, color: HC.primary)),
          ),
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                  color: HC.primary,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 1.5)),
              child: Text(user.bloodGroup,
                  style: inter(8, FontWeight.w700, color: Colors.white)),
            ),
          ),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name,
                  style:
                      HText.bodyMd.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(user.identifier,
                  style: HText.labelSm
                      .copyWith(color: HC.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(user.phone,
                  style: HText.labelSm
                      .copyWith(color: HC.onSurfaceVariant)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, children: [
                StatusPill(
                  eligible ? 'Eligible' : 'Not Eligible',
                  color: eligible ? HC.success : HC.onSurfaceVariant,
                  bg: eligible
                      ? HC.success.withOpacity(0.1)
                      : HC.surfaceContainerHighest,
                ),
                StatusPill(
                  '${user.history.length} donation${user.history.length == 1 ? '' : 's'}',
                  color: HC.primary,
                  bg: HC.primaryFixed.withOpacity(0.5),
                ),
                if (user.lastDonation != null)
                  StatusPill(
                    'Last: ${fmt.format(user.lastDonation!)}',
                    color: HC.onSurfaceVariant,
                    bg: HC.surfaceContainerHighest,
                  ),
              ]),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Remove user',
          icon: const Icon(Icons.person_remove_outlined, color: HC.error),
          onPressed: onRemove,
        ),
      ]),
    );
  }
}
