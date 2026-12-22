import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digihoard/main.dart';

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
}
