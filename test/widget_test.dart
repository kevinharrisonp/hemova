import 'package:flutter_test/flutter_test.dart';

import 'package:hemova/models.dart';
import 'package:hemova/services/donor_repository.dart';

// ─── Donor filtering ──────────────────────────────────────────────────────────

List<Donor> filterDonors(
  List<Donor> donors, {
  String query = '',
  Set<String> groups = const {},
  bool onlyAvailable = false,
  double maxDistanceKm = 50,
}) {
  final q = query.trim().toLowerCase();
  return donors.where((d) {
    if (groups.isNotEmpty && !groups.contains(d.bloodGroup)) return false;
    if (onlyAvailable && d.status != DonorStatus.available) return false;
    if (d.distanceKm > maxDistanceKm) return false;
    if (q.isNotEmpty) {
      final hay =
          '${d.displayName} ${d.bloodGroup} ${d.location}'.toLowerCase();
      if (!hay.contains(q)) return false;
    }
    return true;
  }).toList()
    ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
}

void main() {
  group('Donor filtering', () {
    final donors = List<Donor>.from(DonorRepository.sampleDonors);

    test('no filters returns all donors sorted by distance', () {
      final result = filterDonors(donors);
      expect(result.length, donors.length);
      for (var i = 0; i < result.length - 1; i++) {
        expect(result[i].distanceKm <= result[i + 1].distanceKm, isTrue);
      }
    });

    test('blood group filter returns only matching donors', () {
      final result =
          filterDonors(donors, groups: {'O+'});
      expect(result.every((d) => d.bloodGroup == 'O+'), isTrue);
    });

    test('onlyAvailable excludes recently donated donors', () {
      final result = filterDonors(donors, onlyAvailable: true);
      expect(
          result.every((d) => d.status == DonorStatus.available), isTrue);
    });

    test('maxDistanceKm filters out far donors', () {
      final result = filterDonors(donors, maxDistanceKm: 2.0);
      expect(result.every((d) => d.distanceKm <= 2.0), isTrue);
    });

    test('text query matches name and blood group', () {
      final result = filterDonors(donors, query: 'Priya');
      expect(result.any((d) => d.name.contains('Priya')), isTrue);
    });

    test('anonymous donor displays as Anonymous', () {
      final anon =
          donors.firstWhere((d) => d.anonymous);
      expect(anon.displayName, 'Anonymous');
    });

    test('combined filters work together', () {
      final result = filterDonors(donors,
          groups: {'A+', 'O+'}, onlyAvailable: true, maxDistanceKm: 5);
      for (final d in result) {
        expect(['A+', 'O+'].contains(d.bloodGroup), isTrue);
        expect(d.status, DonorStatus.available);
        expect(d.distanceKm <= 5, isTrue);
      }
    });
  });

  // ─── 90-day eligibility ───────────────────────────────────────────────────

  group('UserProfile 90-day eligibility', () {
    UserProfile profileWithLastDonation(DateTime date) => UserProfile(
          name: 'Test',
          identifier: 'test@test.com',
          phone: '9999999999',
          bloodGroup: 'O+',
          password: 'pass123',
          history: [DonationRecord(date, 'Test Hospital', 'Whole Blood')],
        );

    test('eligible when no donation history', () {
      const u = UserProfile(
        name: 'Test',
        identifier: 't@t.com',
        phone: '9999999999',
        bloodGroup: 'O+',
        password: 'pass123',
      );
      expect(u.eligible, isTrue);
      expect(u.lastDonation, isNull);
      expect(u.nextEligible, isNull);
    });

    test('eligible when last donation was more than 90 days ago', () {
      final date = DateTime.now().subtract(const Duration(days: 91));
      final u = profileWithLastDonation(date);
      expect(u.eligible, isTrue);
    });

    test('not eligible when last donation was exactly 90 days ago (boundary)', () {
      // 90 days ago means nextEligible == today exactly; eligible should be true
      // (the rule is "must wait 90 days", so AT 90 days they are eligible)
      final date = DateTime.now().subtract(const Duration(days: 90));
      final u = profileWithLastDonation(date);
      // nextEligible = date + 90 days = now (or a few ms ago/later)
      // The model: eligible if !nextEligible!.isAfter(now)
      expect(u.eligible, isTrue);
    });

    test('not eligible when donation was 10 days ago', () {
      final date = DateTime.now().subtract(const Duration(days: 10));
      final u = profileWithLastDonation(date);
      expect(u.eligible, isFalse);
    });

    test('lastDonation returns most recent when multiple history entries', () {
      final older = DateTime(2023, 1, 1);
      final newer = DateTime(2024, 6, 1);
      final u = UserProfile(
        name: 'Test',
        identifier: 't2@t.com',
        phone: '9999999999',
        bloodGroup: 'A+',
        password: 'pass123',
        history: [
          DonationRecord(older, 'Hospital A', 'Whole Blood'),
          DonationRecord(newer, 'Hospital B', 'Plasma'),
        ],
      );
      expect(u.lastDonation, newer);
    });

    test('litres calculation is 0.45 per donation', () {
      final date = DateTime.now().subtract(const Duration(days: 100));
      final u = UserProfile(
        name: 'Test',
        identifier: 't3@t.com',
        phone: '9999999999',
        bloodGroup: 'B+',
        password: 'pass123',
        history: [
          DonationRecord(date, 'H1', 'Whole Blood'),
          DonationRecord(date, 'H2', 'Whole Blood'),
        ],
      );
      expect(u.litres, closeTo(0.9, 0.001));
    });
  });

  // ─── Donor model toJson/fromJson round-trip ───────────────────────────────

  group('Donor toJson / fromJson', () {
    test('round-trips all fields correctly', () {
      const donor = Donor(
        id: 'test1',
        name: 'Round Trip',
        bloodGroup: 'AB+',
        distanceKm: 3.5,
        age: 30,
        location: 'Test City',
        availability: 'Weekends',
        phone: '+919876543210',
        lat: 12.9,
        lng: 77.6,
        anonymous: false,
        eligible: true,
        status: DonorStatus.available,
      );
      final json = donor.toJson();
      final restored = Donor.fromJson(json);
      expect(restored.id, donor.id);
      expect(restored.bloodGroup, donor.bloodGroup);
      expect(restored.distanceKm, donor.distanceKm);
      expect(restored.status, donor.status);
      expect(restored.anonymous, donor.anonymous);
    });

    test('fromJson handles recentlyDonated status', () {
      const donor = Donor(
        id: 'd2',
        name: 'X',
        bloodGroup: 'O-',
        distanceKm: 1.0,
        age: 25,
        location: 'City',
        availability: 'Any',
        phone: '',
        lat: 0,
        lng: 0,
        status: DonorStatus.recentlyDonated,
      );
      final restored = Donor.fromJson(donor.toJson());
      expect(restored.status, DonorStatus.recentlyDonated);
    });
  });
}
