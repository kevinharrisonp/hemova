import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/donor_map.dart';
import 'donor_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Donor d) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => DonorDetailsScreen(donor: d)));

  Future<void> _filters(AppState s) async {
    var available = s.onlyAvailable;
    var distance = s.maxDistanceKm;
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Filters', style: HText.headlineSm),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: HC.success,
              title: Text('Available donors only', style: HText.bodyMd),
              value: available,
              onChanged: (v) => setSheet(() => available = v),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Max distance', style: HText.bodyMd),
              Text('${distance.round()} km',
                  style: HText.labelLg.copyWith(color: HC.primary)),
            ]),
            Slider(
              value: distance,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: HC.primary,
              onChanged: (v) => setSheet(() => distance = v),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlineButtonPill(
                  label: 'Reset',
                  icon: Icons.restart_alt,
                  onPressed: () {
                    s.clearFilters();
                    _search.clear();
                    Navigator.pop(ctx);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: 'Apply',
                  radius: 99,
                  onPressed: () {
                    s.applyFilters(available: available, distance: distance);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final donors = s.filteredDonors;
    final user = s.user!;

    return Scaffold(
      appBar: HemovaTopBar(
        onBell: () => showSnack(context, 'No new notifications'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(HC.margin, HC.margin, HC.margin, 0),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Save a Life', style: HText.headlineLgMobile),
                  const SizedBox(height: 4),
                  Text(
                      '${donors.length} donor${donors.length == 1 ? '' : 's'} '
                      '${s.selectedGroups.isEmpty ? 'nearby' : 'matching your filters'}',
                      style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
                ]),
              ),
              CircleAvatar(
                radius: 24,
                backgroundColor: HC.primaryFixed,
                child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: HText.headlineSm.copyWith(color: HC.primary)),
              ),
            ]),
          ),
          const SizedBox(height: HC.sectionGap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HC.margin),
            child: DonorMap(donors: donors, onDonorTap: _open),
          ),
          const SizedBox(height: HC.sectionGap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HC.margin),
            child: TextField(
              controller: _search,
              onChanged: s.setQuery,
              style: HText.bodyMd,
              cursorColor: HC.primary,
              decoration: InputDecoration(
                hintText: 'Search donors by blood group...',
                hintStyle: HText.bodyMd.copyWith(color: HC.onSurfaceVariant),
                prefixIcon: const Icon(Icons.search, color: HC.onSurfaceVariant),
                suffixIcon: IconButton(
                    icon: const Icon(Icons.tune, color: HC.primary),
                    onPressed: () => _filters(s)),
                filled: true,
                fillColor: HC.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: HC.primary.withOpacity(0.5), width: 2)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: HC.margin),
              itemCount: bloodGroups.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final g = bloodGroups[i];
                final sel = s.selectedGroups.contains(g);
                return GestureDetector(
                  onTap: () => s.toggleGroup(g),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sel ? HC.primary : HC.surfaceContainer,
                      borderRadius: BorderRadius.circular(99),
                      border: sel
                          ? null
                          : Border.all(color: HC.outlineVariant.withOpacity(0.3)),
                      boxShadow: sel
                          ? [BoxShadow(color: HC.primary.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
                          : null,
                    ),
                    child: Text(g,
                        style: HText.labelSm.copyWith(
                            color: sel ? Colors.white : HC.onSurface,
                            fontWeight: FontWeight.w600)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: HC.sectionGap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HC.margin),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Nearby Donors', style: HText.headlineSm),
              TextButton(
                onPressed: () {
                  s.clearFilters();
                  _search.clear();
                },
                child: Text('View All',
                    style: HText.labelSm.copyWith(color: HC.primary)),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          if (donors.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(children: [
                const Icon(Icons.search_off, size: 48, color: HC.onSurfaceVariant),
                const SizedBox(height: 12),
                Text('No donors match your search',
                    style: HText.bodyMd.copyWith(color: HC.onSurfaceVariant)),
              ]),
            )
          else
            for (final d in donors)
              Padding(
                padding: const EdgeInsets.fromLTRB(HC.margin, 0, HC.margin, 12),
                child: _DonorTile(donor: d, onTap: () => _open(d)),
              ),
        ],
      ),
    );
  }
}

class _DonorTile extends StatelessWidget {
  final Donor donor;
  final VoidCallback onTap;
  const _DonorTile({required this.donor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dim = !donor.canContact;
    return Opacity(
      opacity: dim ? 0.7 : 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: HC.cardShadow,
          border: Border.all(color: HC.outlineVariant.withOpacity(0.1)),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                DonorAvatar(donor: donor),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(donor.displayName,
                        style: HText.bodyMd.copyWith(
                            fontWeight: FontWeight.w600,
                            color: dim ? HC.onSurfaceVariant : HC.onSurface)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: HC.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text('${donor.distanceKm} km away',
                          style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
                    ]),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      if (donor.status == DonorStatus.available)
                        const StatusPill('Available')
                      else
                        StatusPill('Recently Donated',
                            color: HC.onSurfaceVariant, bg: HC.surfaceContainerHighest),
                      if (donor.eligible && donor.status == DonorStatus.available && !donor.anonymous)
                        const StatusPill('Eligible'),
                    ]),
                  ]),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: (dim ? HC.onSurfaceVariant : HC.primary).withOpacity(0.07),
                      shape: BoxShape.circle),
                  child: Icon(Icons.chevron_right,
                      color: dim ? HC.onSurfaceVariant : HC.primary),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
