// Alternative Ampero App: an open-source editor for the Hotone Ampero Mini with an MCP server.
// Demo mode runs on a virtual pedal; the real pedal follows once the protocol is confirmed.
import 'dart:convert';

import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n.dart';
import 'screenshots.dart';
import 'state/app_controller.dart';
import 'state/paths.dart';
import 'state/settings.dart';
import 'theme.dart';
import 'ui/connect_screen.dart';
import 'ui/editor_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_screenshotsDir.isNotEmpty) return _screenshots();
  final app = AppController(
    library: await loadBundledLibrary(rootBundle),
    compensation: await loadBundledCompensation(rootBundle),
    settings: AppSettings.load(),
    settingsFile: AppPaths.settingsFile,
    demoFile: AppPaths.demoFile,
    userRecipesDir: AppPaths.recipes,
  )..loadUserRecipes();
  runApp(AmperoApp(app: app));
  await app.loadCatalog();
}

/// --dart-define=SCREENSHOTS=<folder>: make the README screenshots and quit (see screenshots.dart).
const _screenshotsDir = String.fromEnvironment('SCREENSHOTS');

Future<void> _screenshots() async {
  final app = AppController(
    library: await loadBundledLibrary(rootBundle),
    compensation: await loadBundledCompensation(rootBundle),
  );
  await makeScreenshots(app, _screenshotsDir);
}

/// Recipes copied into assets/library/recipes by tool/sync_library.sh.
Future<RecipeLibrary> loadBundledLibrary(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final paths = manifest.listAssets().where((p) => p.startsWith('assets/library/recipes/') && p.endsWith('.json'));
  return RecipeLibrary.fromJsonStrings([for (final p in paths) await bundle.loadString(p)]);
}

Future<CompensationTable> loadBundledCompensation(AssetBundle bundle) async {
  try {
    return CompensationTable.fromJson(
        jsonDecode(await bundle.loadString('assets/library/compensation.json')) as Map<String, dynamic>);
  } catch (_) {
    return CompensationTable.empty();
  }
}

class AmperoApp extends StatelessWidget {
  const AmperoApp({super.key, required this.app, this.frameSize});
  final AppController app;

  /// Lays the app out as if the window had this size (screenshots); null = the real window.
  final Size? frameSize;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => MaterialApp(
          title: 'Alternative Ampero',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          // the UI language also sets the text direction (Arabic, Hebrew, Persian, Urdu: right to left)
          // and the language of Flutter's own texts (tooltips, text fields)
          locale: Locale(tr.code),
          supportedLocales: [for (final code in appLanguages.keys) Locale(code)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: frameSize == null
              ? null
              : (context, child) =>
                  MediaQuery(data: MediaQuery.of(context).copyWith(size: frameSize), child: child!),
          // a language or theme change rebuilds everything, const widgets included
          home: KeyedSubtree(
            key: ValueKey('${tr.code}/${uiTheme.id}'),
            child: Scaffold(
              body: SafeArea(child: app.connected ? EditorScreen(app: app) : ConnectScreen(app: app)),
            ),
          ),
        ),
      );
}
