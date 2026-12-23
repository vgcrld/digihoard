import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digihoard/main.dart';
import 'package:digihoard/models/models.dart';
import 'package:digihoard/widgets/photo_with_boxes.dart';

void main() {
  testWidgets('App starts without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const DigiHoardApp());
    await tester.pump();
    
    // App should start without throwing errors
    expect(tester.takeException(), isNull);
  });

  testWidgets('App shows loading or home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const DigiHoardApp());
    await tester.pump();
    
    // Should show either the loading indicator or the main content
    final loading = find.byType(CircularProgressIndicator);
    final homeContent = find.text('DigiHoard');
    
    expect(loading.evaluate().isNotEmpty || homeContent.evaluate().isNotEmpty, isTrue);
  });

  testWidgets('Photo preview opens full screen for pinch zoom',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhotoWithBoxes(
            imageBytes: null,
            placeholder: const ColoredBox(color: Colors.orange),
            items: [
              DetectedItem(
                id: 'mug',
                name: 'red mug',
                x: 0.1,
                y: 0.2,
                width: 0.3,
                height: 0.4,
              ),
            ],
            selectedItemId: null,
            onItemTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.byTooltip('Open full screen'), findsOneWidget);

    await tester.tap(find.byTooltip('Open full screen'));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(find.text('red mug'), findsWidgets);
  });

  testWidgets('Removed items are marked with an X on the photo',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhotoWithBoxes(
            imageBytes: null,
            placeholder: const ColoredBox(color: Colors.orange),
            items: [
              DetectedItem(
                id: 'mug',
                name: 'red mug',
                x: 0.1,
                y: 0.2,
                width: 0.3,
                height: 0.4,
                isRemoved: true,
              ),
            ],
            selectedItemId: null,
            onItemTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('red mug · Removed'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  test('containedImageRect letterboxes a wide photo in a tall view', () {
    final rect = containedImageRect(
      const Size(400, 400),
      const Size(800, 400),
    );
    expect(rect.width, 400);
    expect(rect.height, 200);
    expect(rect.left, 0);
    expect(rect.top, 100);
  });
}
