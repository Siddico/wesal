import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/core/constants/mosque_amenities.dart';

void main() {
  test('MosqueAmenities.byKey resolves known keys and returns null otherwise', () {
    expect(MosqueAmenities.byKey('women')?.label, 'مصلى نساء');
    expect(MosqueAmenities.byKey('parking')?.label, 'مواقف سيارات');
    expect(MosqueAmenities.byKey('unknown'), isNull);
  });

  test('MosqueAmenities.todayKey formats yyyyMMdd consistently', () {
    expect(MosqueAmenities.todayKey(DateTime(2026, 3, 5)), '20260305');
    expect(MosqueAmenities.todayKey(DateTime(2026, 12, 31)), '20261231');
  });
}
