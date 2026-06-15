import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magang_project/main.dart';

void main() {
  testWidgets('CampusConnect smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: CampusConnectApp()));

    // Verify that login or loading starts.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
