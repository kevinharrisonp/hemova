import 'dart:convert';

import 'package:flutter/foundation.dart';

enum DonorStatus { available, recentlyDonated }

class DonationRecord {
  final DateTime date;
  final String place;
  final String type;
  const DonationRecord(this.date, this.place, this.type);

  Map<String, dynamic> toJson() =>
      {'date': date.toIso8601String(), 'place': place, 'type': type};
  factory DonationRecord.fromJson(Map<String, dynamic> j) => DonationRecord(
      DateTime.parse(j['date']), j['place'] as String, j['type'] as String);
}

class Donor {
  final String id;
  final String name;
  final String bloodGroup; // e.g. "O+"
  final double distanceKm;
  final int age;
  final String location;
  final String availability;
  final String phone;
  final bool anonymous;
  final bool eligible;
  final DonorStatus status;
  final String? avatarAsset;
  final double lat;
  final double lng;
  final List<DonationRecord> history;

  const Donor({
    required this.id,
    required this.name,
    required this.bloodGroup,
    required this.distanceKm,
    required this.age,
    required this.location,
    required this.availability,
    required this.phone,
    required this.lat,
    required this.lng,
    this.anonymous = false,
    this.eligible = true,
    this.status = DonorStatus.available,
    this.avatarAsset,
    this.history = const [],
  });

  String get displayName => anonymous ? 'Anonymous' : name;
  bool get canContact => status == DonorStatus.available && !anonymous;

  String get bloodGroupLong {
    final base = bloodGroup.substring(0, bloodGroup.length - 1);
    final sign = bloodGroup.endsWith('+') ? 'Positive' : 'Negative';
    return '$base $sign';
  }

  Donor copyWith({
    String? id,
    String? name,
    String? bloodGroup,
    double? distanceKm,
    int? age,
    String? location,
    String? availability,
    String? phone,
    bool? anonymous,
    bool? eligible,
    DonorStatus? status,
    ValueGetter<String?>? avatarAsset,
    double? lat,
    double? lng,
    List<DonationRecord>? history,
  }) =>
      Donor(
        id: id ?? this.id,
        name: name ?? this.name,
        bloodGroup: bloodGroup ?? this.bloodGroup,
        distanceKm: distanceKm ?? this.distanceKm,
        age: age ?? this.age,
        location: location ?? this.location,
        availability: availability ?? this.availability,
        phone: phone ?? this.phone,
        anonymous: anonymous ?? this.anonymous,
        eligible: eligible ?? this.eligible,
        status: status ?? this.status,
        avatarAsset: avatarAsset != null ? avatarAsset() : this.avatarAsset,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        history: history ?? this.history,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bloodGroup': bloodGroup,
        'distanceKm': distanceKm,
        'age': age,
        'location': location,
        'availability': availability,
        'phone': phone,
        'anonymous': anonymous,
        'eligible': eligible,
        'status': status.name,
        'avatarAsset': avatarAsset,
        'lat': lat,
        'lng': lng,
        'history': history.map((e) => e.toJson()).toList(),
      };

  factory Donor.fromJson(Map<String, dynamic> j) => Donor(
        id: j['id'] as String,
        name: j['name'] as String,
        bloodGroup: j['bloodGroup'] as String,
        distanceKm: (j['distanceKm'] as num).toDouble(),
        age: j['age'] as int,
        location: j['location'] as String,
        availability: j['availability'] as String,
        phone: j['phone'] as String,
        anonymous: j['anonymous'] as bool? ?? false,
        eligible: j['eligible'] as bool? ?? true,
        status: DonorStatus.values.firstWhere((s) => s.name == j['status'],
            orElse: () => DonorStatus.available),
        avatarAsset: j['avatarAsset'] as String?,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        history: (j['history'] as List? ?? [])
            .map((e) => DonationRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class UserProfile {
  final String name;
  final String identifier; // email or phone
  final String phone;
  final String bloodGroup;
  final String password;
  final List<DonationRecord> history;
  final String? avatarPath; // path to user-picked photo (null = default)

  const UserProfile({
    required this.name,
    required this.identifier,
    required this.phone,
    required this.bloodGroup,
    required this.password,
    this.history = const [],
    this.avatarPath,
  });

  DateTime? get lastDonation => history.isEmpty
      ? null
      : (history.toList()..sort((a, b) => b.date.compareTo(a.date))).first.date;

  /// Whole-blood donors must wait 90 days between donations.
  DateTime? get nextEligible => lastDonation?.add(const Duration(days: 90));

  bool get eligible =>
      nextEligible == null || !nextEligible!.isAfter(DateTime.now());

  double get litres => history.length * 0.45;

  UserProfile copyWith({
    String? name,
    String? identifier,
    String? phone,
    String? bloodGroup,
    String? password,
    List<DonationRecord>? history,
    ValueGetter<String?>? avatarPath,
  }) =>
      UserProfile(
        name: name ?? this.name,
        identifier: identifier ?? this.identifier,
        phone: phone ?? this.phone,
        bloodGroup: bloodGroup ?? this.bloodGroup,
        password: password ?? this.password,
        history: history ?? this.history,
        avatarPath: avatarPath != null ? avatarPath() : this.avatarPath,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'identifier': identifier,
        'phone': phone,
        'bloodGroup': bloodGroup,
        'password': password,
        'history': history.map((e) => e.toJson()).toList(),
        'avatarPath': avatarPath,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] as String,
        identifier: j['identifier'] as String,
        phone: j['phone'] as String,
        bloodGroup: j['bloodGroup'] as String,
        password: j['password'] as String,
        history: (j['history'] as List? ?? [])
            .map((e) => DonationRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        avatarPath: j['avatarPath'] as String?,
      );

  String encode() => jsonEncode(toJson());
  factory UserProfile.decode(String s) =>
      UserProfile.fromJson(jsonDecode(s) as Map<String, dynamic>);
}

const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
