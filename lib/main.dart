import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/state/app_session.dart';
import 'providers/app_providers.dart';
import 'services/prefs_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  final PrefsService prefsService = PrefsService(sharedPreferences);

  runApp(
    ProviderScope(
      overrides: <Override>[
        prefsProvider.overrideWithValue(prefsService),
        appSessionProvider.overrideWithValue(
          AppSession(onboardingDone: prefsService.onboardingDone),
        ),
      ],
      child: const NoorApp(),
    ),
  );
}
