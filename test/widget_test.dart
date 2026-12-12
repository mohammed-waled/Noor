import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/models/surah.dart';
import 'package:noor_quran/widgets/surah_tile.dart';

void main() {
  testWidgets('صف السورة بيعرض الاسم وعدد الآيات', (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SurahTile(
            surah: const Surah(
              number: 18,
              name: 'الكهف',
              englishName: 'Al-Kahf',
              englishNameTranslation: 'The Cave',
              numberOfAyahs: 110,
              revelationType: 'Meccan',
            ),
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('الكهف'), findsOneWidget);
    expect(find.text('مكية • 110 آية'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);

    await tester.tap(find.byType(SurahTile));
    expect(tapped, isTrue);
  });
}
