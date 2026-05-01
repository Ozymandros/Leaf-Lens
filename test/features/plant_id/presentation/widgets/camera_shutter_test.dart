import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_lens/features/plant_id/presentation/widgets/camera_shutter.dart';

void main() {
  group('CameraShutter', () {
    testWidgets(
      'should render the inner circle when enabled',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: CameraShutter(
                  isEnabled: true,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        );

        // Should find the inner white circle (enabled state).
        final innerCircle = tester.widget<Container>(
          find.descendant(
            of: find.byType(CameraShutter),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).color == Colors.white,
            ),
          ),
        );
        expect(innerCircle, isNotNull);
      },
    );

    testWidgets(
      'should show loading indicator when disabled',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Center(
                child: CameraShutter(
                  isEnabled: false,
                  onPressed: null,
                ),
              ),
            ),
          ),
        );

        // The shutter should not show the white inner circle when disabled.
        final innerCircles = tester.widgetList<Container>(
          find.descendant(
            of: find.byType(CameraShutter),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).color == Colors.white,
            ),
          ),
        );
        expect(innerCircles, isEmpty);
      },
    );

    testWidgets(
      'should call onPressed when tapped while enabled',
      (tester) async {
        var wasPressed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: CameraShutter(
                  isEnabled: true,
                  onPressed: () => wasPressed = true,
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byType(CameraShutter));
        expect(wasPressed, isTrue);
      },
    );

    testWidgets(
      'should not call onPressed when tapped while disabled',
      (tester) async {
        var wasPressed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: CameraShutter(
                  isEnabled: false,
                  onPressed: () => wasPressed = true,
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byType(CameraShutter));
        expect(wasPressed, isFalse);
      },
    );
  });
}
