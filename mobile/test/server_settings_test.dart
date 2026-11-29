import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api_client.dart';
import 'package:mobile/core/api_config.dart';
import 'package:mobile/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ApiConfig.resetBaseUrl();
  });

  tearDown(() async {
    await ApiConfig.resetBaseUrl();
  });

  testWidgets('saving server URL closes the settings dialog safely', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    await tester.tap(find.text('Server connection').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'https://ticket-master-server-production.up.railway.app',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(
      ApiConfig.baseUrl,
      'https://ticket-master-server-production.up.railway.app',
    );
    expect(find.text('Server URL saved.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('validates URL scheme and removes trailing slashes', () async {
    await expectLater(
      ApiConfig.setBaseUrl('ftp://api.example.test'),
      throwsA(isA<FormatException>()),
    );

    await ApiConfig.setBaseUrl(' https://api.example.test/// ');

    expect(ApiConfig.baseUrl, 'https://api.example.test');
  });

  test(
    'falls back to API_BASE_URL dart-define when no URL is stored',
    () async {
      await ApiConfig.load();

      expect(
        ApiConfig.baseUrl,
        const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue:
              'https://ticket-master-server-production.up.railway.app',
        ),
      );
    },
  );

  test(
    'existing clients and image URLs use the saved address immediately',
    () async {
      final apiClient = ApiClient();

      await ApiConfig.setBaseUrl('https://api.example.test///');

      expect(apiClient.effectiveBaseUrl, 'https://api.example.test');
      expect(
        ApiConfig.imageUrl('/uploads/event.png'),
        'https://api.example.test/uploads/event.png',
      );
    },
  );
}
