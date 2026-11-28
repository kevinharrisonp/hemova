import 'package:flutter_test/flutter_test.dart';
import 'package:hemova/models.dart';

void main() {
  test('eligibility uses a 90 day gap', () {
    final recent = UserProfile(
      name: 'A', identifier: 'a@b.co', phone: '9999999999', bloodGroup: 'O+', password: 'x',
      history: [DonationRecord(DateTime.now().subtract(const Duration(days: 10)), 'X', 'Whole Blood')],
    );
    final old = recent.copyWith(
      history: [DonationRecord(DateTime.now().subtract(const Duration(days: 120)), 'X', 'Whole Blood')],
    );
    expect(recent.eligible, isFalse);
    expect(old.eligible, isTrue);
  });
}
