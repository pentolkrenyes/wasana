import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wasana_mobile/app/app.dart';
import 'package:wasana_mobile/core/constants/app_constants.dart';

void main() {
  testWidgets('Bootstrap WASANA app renders brand identity and config', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: WasanaApp()));

    expect(find.text(AppConstants.fullBusinessName), findsOneWidget);
    expect(find.text(AppConstants.tagline), findsOneWidget);
    expect(find.text(AppConstants.timezone), findsOneWidget);
  });
}
