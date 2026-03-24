import 'package:flutter/material.dart';

import 'src/app.dart';
// repositories
import 'package:cake_it_app/src/data/repositories/cake_repository.dart';
import 'src/settings/settings_controller.dart';
import 'src/settings/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // tune image cache
  PaintingBinding.instance.imageCache.maximumSize = 50; // maximum images
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20; // 50MB

  // Set up the SettingsController, which will glue user settings to multiple
  // Flutter Widgets.
  final settingsController = SettingsController(SettingsService());

  // Load the user's preferred theme while the splash screen is displayed.
  // This prevents a sudden theme change when the app is first displayed.
  await settingsController.loadSettings();

  // Run the app and pass in the SettingsController. The app listens to the
  // SettingsController for changes, then passes it further down to the
  // SettingsView.
  runApp(MyApp(settingsController: settingsController, cakeRepository: CakeRepository()));
}
