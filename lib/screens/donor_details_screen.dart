import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class DonorDetailsScreen extends StatelessWidget {
  final Donor donor;
  const DonorDetailsScreen({super.key, required this.donor});

  Future<void> _launch(BuildContext context, Uri uri) async {
    final ok = await canLaunchUrl(uri) && await launchUrl(uri);
    if (!ok && context.mounted) {
      showSnack(context, 'Could not open ${uri.scheme} on this device');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM dd, yyyy');
    final contactable = donor.canContact && donor.phone.isNotEmpty;
    final eligible = donor.eligible && donor.status == DonorStatus.available;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black12,
        elevation: 1,
        title: Text('Donor Details', style: HText.headlineSm),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 140),
        children: [
          const SizedBox(height: 32),
          Column(children: [
            Stack(children: [
              Container(
                decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 6)),
                ], border: Border.all(color: Colors.white, width: 4)),
                child: donor.avatarAsset != null
                    ? ClipOval(child: Image.asset(donor.avatarAsset!, width: 128, height: 128, fit: BoxFit.cover))
                    : CircleAvatar(
                        radius: 64,
                        backgroundColor: donor.anonymous ? HC.surfaceContainerHigh : HC.primaryFixed,
                        child: donor.anonymous
                            ? const Icon(Icons.person_outline, size: 56, color: HC.onSurfaceVariant)
                            : Text(
                                donor.name.split(' ').map((p) => p[0]).take(2).join().toUpperCase(),
                                style: inter(44, FontWeight.w700, color: HC.primary)),
                      ),
              ),
              if (eligible)
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                        color: HC.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.check, size: 16, color: Colors.white),
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            Text(donor.displayName, style: HText.headlineLgMobile),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Chip(Icons.water_drop_outlined, donor.bloodGroup, HC.primary),
              const SizedBox(width: 8),
              _Chip(Icons.near_me_outlined, '${donor.distanceKm} km', HC.secondary),
            ]),
          ]),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              CardBox(
                radius: 12,
                padding: const EdgeInsets.all(16),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                        color: (eligible ? HC.secondary : HC.onSurfaceVariant).withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: Icon(eligible ? Icons.verified_outlined : Icons.schedule,
                        color: eligible ? HC.secondary : HC.onSurfaceVariant),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('CURRENT STATUS',
                          style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(eligible ? 'Eligible to Donate' : 'Recently Donated',
                          style: HText.headlineSm.copyWith(
                              color: eligible ? HC.secondary : HC.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(
                          eligible
                              ? 'Ready for urgent requests.'
                              : 'Not available until the 90-day gap has passed.',
                          style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              CardBox(
                radius: 12,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Donor Information', style: HText.headlineSm),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 16,
                    children: [
                      _Info('Blood Group', donor.bloodGroupLong, highlight: true),
                      _Info('Age', '${donor.age} Years'),
                      _Info('Location', donor.location),
                      _Info('Availability', donor.availability),
                    ],
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              CardBox(
                radius: 12,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Donation History', style: HText.headlineSm),
                    Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                      Text('${donor.history.length}',
                          style: HText.headlineMd.copyWith(color: HC.primary)),
                      const SizedBox(width: 4),
                      Text('total',
                          style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
                    ]),
                  ]),
                  const SizedBox(height: 20),
                  if (donor.history.isEmpty)
                    Text('No donation history shared.',
                        style: HText.bodySm.copyWith(color: HC.onSurfaceVariant))
                  else
                    for (var i = 0; i < donor.history.length; i++)
                      _TimelineItem(
                        record: donor.history[i],
                        date: fmt.format(donor.history[i].date),
                        first: i == 0,
                        last: i == donor.history.length - 1,
                      ),
                ]),
              ),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 24, offset: const Offset(0, -4))
        ]),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(
                child: OutlineButtonPill(
                  label: 'Message',
                  icon: Icons.chat_bubble_outline,
                  onPressed: contactable
                      ? () => _launch(context, Uri(scheme: 'sms', path: donor.phone,
                          queryParameters: {'body': 'Hi ${donor.name.split(' ').first}, I found you on HEMOVA and need your help with a blood donation.'}))
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: 'Call Donor',
                  icon: Icons.call,
                  radius: 99,
                  onPressed: contactable
                      ? () => _launch(context, Uri(scheme: 'tel', path: donor.phone))
                      : null,
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Chip(this.icon, this.text, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(text, style: HText.labelLg.copyWith(color: color)),
        ]),
      );
}

class _Info extends StatelessWidget {
  final String label, value;
  final bool highlight;
  const _Info(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(value,
              style: HText.bodyLg.copyWith(
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
                  color: highlight ? HC.primary : HC.onSurface)),
        ],
      );
}

class _TimelineItem extends StatelessWidget {
  final DonationRecord record;
  final String date;
  final bool first, last;
  const _TimelineItem(
      {required this.record, required this.date, required this.first, required this.last});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 24,
            child: Column(children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: first ? HC.primary : const Color(0xFFC8C6C6),
                  shape: BoxShape.circle,
                  boxShadow: first
                      ? [BoxShadow(color: HC.primaryContainer.withOpacity(0.1), spreadRadius: 4)]
                      : null,
                ),
              ),
              if (!last) Expanded(child: Container(width: 2, color: HC.surfaceContainerHigh)),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 24, left: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(date, style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(record.place, style: HText.bodyMd.copyWith(fontWeight: FontWeight.w500)),
                Text(record.type, style: HText.bodySm.copyWith(color: HC.onSurfaceVariant)),
              ]),
            ),
          ),
        ]),
      );
}
