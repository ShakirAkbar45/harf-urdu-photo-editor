import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/settings_controller.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Draw behind the status and navigation bars (Android 15+ expects this).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  _registerFontLicenses();

  final settings = SettingsController();
  await settings.load();

  runApp(HarfApp(settings: settings));
}

/// The bundled fonts use the SIL Open Font License. Registering the
/// licence text makes it show up on the "Open-source licences" page.
void _registerFontLicenses() {
  const fonts = {
    'Noto Nastaliq Urdu': 'assets/licenses/OFL-NotoNastaliqUrdu.txt',
    'Gulzar': 'assets/licenses/OFL-Gulzar.txt',
    'Noto Naskh Arabic': 'assets/licenses/OFL-NotoNaskhArabic.txt',
    'Lateef': 'assets/licenses/OFL-Lateef.txt',
    'Inter': 'assets/licenses/OFL-Inter.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final entry in fonts.entries) {
      final text = await rootBundle.loadString(entry.value);
      yield LicenseEntryWithLineBreaks([entry.key], text);
    }
  });
}

class HarfApp extends StatelessWidget {
  const HarfApp({super.key, required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Harf · Urdu on Photos',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: settings.themeMode,
          home: HomeScreen(settings: settings),
        );
      },
    );
  }
}
