import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/core/theme/app_theme.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/form/mosque_amenities_selector.dart';
import 'package:wassal/features/mosques/presentation/widgets/mosque_card.dart';

void main() {
  final sampleMosque = MosqueEntity(
    id: 'test-1',
    name: 'مسجد الفتح الإسلامي',
    city: 'القاهرة',
    location: const GeoPoint(30.0444, 31.2357),
    latitude: 30.0444,
    longitude: 31.2357,
    rating: 4.8,
    ratingsCount: 19,
    verificationCount: 7,
    repeatedDua: true,
    duaRepetition: DuaRepetition.always,
    formattedAddress: 'شارع النيل، الزمالك، القاهرة',
    creatorName: 'أحمد',
    status: MosqueStatus.approved,
    createdBy: 'u1',
    createdAt: DateTime(2026, 3, 1),
  );

  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets(
      'MosqueCard renders cleanly in RTL ${brightness.name} mode without overflow',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: brightness == Brightness.light
                ? AppTheme.lightTheme
                : AppTheme.darkTheme,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SingleChildScrollView(
                  child: MosqueCard(
                    mosque: sampleMosque,
                    userLatitude: 30.0500,
                    userLongitude: 31.2400,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.text('مسجد الفتح الإسلامي'), findsOneWidget);
        expect(find.text('القاهرة'), findsOneWidget);
        expect(find.text('4.8'), findsOneWidget);
        expect(find.text('(19)'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('يدعو بتزويج الشباب دائماً'), findsOneWidget);
        expect(find.textContaining('أحمد'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'MosqueAmenitiesSelector selected chips have readable contrast in ${brightness.name} mode',
      (tester) async {
        final isDark = brightness == Brightness.dark;
        await tester.pumpWidget(
          MaterialApp(
            theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: MosqueAmenitiesSelector(
                  rakahCount: 8,
                  onRakahChanged: (_) {},
                  selectedAmenities: const {'women', 'parking'},
                  onAmenityToggled: (_, _) {},
                ),
              ),
            ),
          ),
        );

        final rakahLabel = tester.widget<Text>(find.text('8 ركعة'));
        final womenLabel = tester.widget<Text>(find.text('مصلى نساء'));
        expect(rakahLabel.style?.color, isNot(const Color(0xFF0E1D30)));
        expect(womenLabel.style?.color, isNot(const Color(0xFF0E1D30)));
        expect(rakahLabel.style?.fontFamily, AppTheme.fontFamily);
        expect(womenLabel.style?.fontFamily, AppTheme.fontFamily);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
