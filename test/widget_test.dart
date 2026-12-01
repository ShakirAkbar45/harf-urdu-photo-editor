import 'package:flutter_test/flutter_test.dart';
import 'package:harf/main.dart';
import 'package:harf/models/text_layer.dart';
import 'package:harf/services/settings_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Home screen shows the main actions', (tester) async {
    final settings = SettingsController();
    await settings.load();
    await tester.pumpWidget(HarfApp(settings: settings));
    await tester.pumpAndSettle();

    expect(find.text('Choose a photo'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Start from a template'), findsOneWidget);
  });

  testWidgets('Opening a template shows the editor with its text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final settings = SettingsController();
    await settings.load();
    await tester.pumpWidget(HarfApp(settings: settings));
    await tester.pumpAndSettle();

    await tester.tap(find.text('عید مبارک').first);
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsWidgets);
    expect(find.text('Export'), findsOneWidget);
  });

  test('TextLayer.copyWith keeps the id and changes only given fields', () {
    const layer = TextLayer(id: 'a', text: 'سلام');
    final moved = layer.copyWith(center: const Offset(0.2, 0.3));
    expect(moved.id, 'a');
    expect(moved.text, 'سلام');
    expect(moved.center, const Offset(0.2, 0.3));
    expect(moved.font, UrduFont.nastaliq);
  });

  test('Theme mode setting is remembered', () async {
    final settings = SettingsController();
    await settings.load();
    await settings.setThemeMode(ThemeMode.dark);

    final reloaded = SettingsController();
    await reloaded.load();
    expect(reloaded.themeMode, ThemeMode.dark);
  });
}
