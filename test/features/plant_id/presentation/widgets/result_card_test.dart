import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_lens/features/plant_id/domain/entities/plant.dart';
import 'package:leaf_lens/features/plant_id/presentation/widgets/result_card.dart';

void main() {
  group('ResultCard', () {
    const testPlant = Plant(
      commonName: 'Dandelion',
      scientificName: 'Taraxacum officinale',
      family: 'Asteraceae',
      description: 'Known scientifically as Taraxacum officinale, '
          'Dandelion is a member of the Asteraceae family. '
          'This family includes a diverse range of species.\n\n'
          'Dandelion is commonly found in temperate regions. '
          'It thrives in well-drained soil.\n\n'
          'This species plays an important ecological role.',
      confidence: 0.85,
      imagePath: '/test/dandelion.jpg',
    );

    testWidgets(
      'should display the common name',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ResultCard(plant: testPlant),
            ),
          ),
        );

        expect(find.text('Dandelion'), findsOneWidget);
        expect(
          find.byKey(const Key('result_card_common_name')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'should display the scientific name in italics',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ResultCard(plant: testPlant),
            ),
          ),
        );

        final scientificName = tester.widget<Text>(
          find.byKey(const Key('result_card_scientific_name')),
        );
        expect(scientificName.data, 'Taraxacum officinale');
        expect(scientificName.style?.fontStyle, FontStyle.italic);
      },
    );

    testWidgets(
      'should display the plant family',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ResultCard(plant: testPlant),
            ),
          ),
        );

        expect(
          find.byKey(const Key('result_card_family')),
          findsOneWidget,
        );
        expect(find.textContaining('Asteraceae'), findsAtLeast(1));
      },
    );

    testWidgets(
      'should display the confidence score as a percentage',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ResultCard(plant: testPlant),
            ),
          ),
        );

        expect(find.text('85.0%'), findsOneWidget);
      },
    );

    testWidgets(
      'should display the plant description',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ResultCard(plant: testPlant),
            ),
          ),
        );

        final description = tester.widget<Text>(
          find.byKey(const Key('result_card_description')),
        );
        expect(description.data, testPlant.description);
      },
    );

    testWidgets(
      'should format confidence with one decimal place',
      (tester) async {
        const lowConfidencePlant = Plant(
          commonName: 'Test',
          scientificName: 'Testus testus',
          family: 'Testaceae',
          description: 'Description.',
          confidence: 0.123456,
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ResultCard(plant: lowConfidencePlant),
            ),
          ),
        );

        expect(find.text('12.3%'), findsOneWidget);
      },
    );
  });
}
