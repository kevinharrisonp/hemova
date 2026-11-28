import '../models.dart';

/// Donor data store.
///
/// `donors` is a mutable live list—AdminState keeps it in sync with
/// SharedPreferences so both the user Home screen and admin panel always see
/// the same data without an extra ChangeNotifier call.
///
/// `sampleDonors` is the immutable seed set used for "Reset to sample data".
class DonorRepository {
  static const centre = (lat: 12.9352, lng: 77.6245); // Koramangala

  /// Original seed set — never mutated.
  static final List<Donor> sampleDonors = [
    Donor(
      id: 'd1',
      name: 'Arun Kumar',
      bloodGroup: 'O+',
      distanceKm: 1.2,
      age: 28,
      location: 'Koramangala',
      availability: 'Weekends',
      phone: '+919876500001',
      lat: 12.9411,
      lng: 77.6190,
      avatarAsset: 'assets/images/headshot.png',
      history: [
        DonationRecord(DateTime.utc(2023, 10, 12), 'Apollo Hospital, Bannerghatta', 'Whole Blood'),
        DonationRecord(DateTime.utc(2023, 2, 5), 'Manipal Hospital, HAL', 'Platelets'),
      ],
    ),
    Donor(
      id: 'd2',
      name: 'Priya S.',
      bloodGroup: 'A+',
      distanceKm: 2.4,
      age: 31,
      location: 'HSR Layout',
      availability: 'Evenings',
      phone: '+919876500002',
      lat: 12.9121,
      lng: 77.6446,
      history: [
        DonationRecord(DateTime.utc(2024, 1, 20), 'St. John\'s Medical College', 'Whole Blood'),
      ],
    ),
    Donor(
      id: 'd3',
      name: 'Anonymous',
      bloodGroup: 'O-',
      distanceKm: 3.1,
      age: 34,
      location: 'BTM Layout',
      availability: 'Weekdays',
      phone: '',
      lat: 12.9166,
      lng: 77.6101,
      anonymous: true,
      eligible: false,
      status: DonorStatus.recentlyDonated,
    ),
    Donor(
      id: 'd4',
      name: 'Meera Nair',
      bloodGroup: 'B+',
      distanceKm: 3.8,
      age: 26,
      location: 'Indiranagar',
      availability: 'Weekends',
      phone: '+919876500004',
      lat: 12.9784,
      lng: 77.6408,
      history: [
        DonationRecord(DateTime.utc(2024, 3, 3), 'Red Cross Mobile Camp', 'Whole Blood'),
      ],
    ),
    Donor(
      id: 'd5',
      name: 'Rahul Verma',
      bloodGroup: 'AB-',
      distanceKm: 4.6,
      age: 39,
      location: 'Jayanagar',
      availability: 'Anytime',
      phone: '+919876500005',
      lat: 12.9308,
      lng: 77.5838,
      history: [
        DonationRecord(DateTime.utc(2023, 11, 11), 'Narayana Health City', 'Whole Blood'),
        DonationRecord(DateTime.utc(2023, 6, 2), 'Narayana Health City', 'Plasma'),
      ],
    ),
    Donor(
      id: 'd6',
      name: 'Sana Iqbal',
      bloodGroup: 'A-',
      distanceKm: 5.2,
      age: 29,
      location: 'Richmond Town',
      availability: 'Evenings',
      phone: '+919876500006',
      lat: 12.9634,
      lng: 77.5993,
      history: [
        DonationRecord(DateTime.utc(2024, 2, 14), 'Fortis Hospital', 'Whole Blood'),
      ],
    ),
  ];

  /// Live, mutable donor list (kept in sync by AdminState).
  static final List<Donor> donors = List.from(sampleDonors);

  static Donor byId(String id) => donors.firstWhere((d) => d.id == id);
}
