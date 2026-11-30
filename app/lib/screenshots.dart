// README screenshots, made by the app itself on the demo pedal:
//   cd app && flutter run -d macos --dart-define=SCREENSHOTS=$PWD/../docs/screenshots
// Nothing of the player's own goes in: fresh demo slots from the library, default settings,
// no own recipes, nothing written except the PNG files. The app quits when it is done.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'main.dart';
import 'state/app_controller.dart';
import 'theme.dart';

/// Languages that get an editor screenshot (English also gets the connect screen, the library and
/// the editor in every other theme).
const screenshotLanguages = ['en', 'pl', 'de', 'ja', 'zh', 'ar', 'he', 'hi', 'uk'];

/// Logical size of every screenshot; saved at 2x.
const screenshotSize = Size(1280, 800);

/// The preset shown in the editor (falls back to the first slot).
const _shownPreset = 'Gilmour DSOTM';

Future<void> makeScreenshots(AppController app, String dir) async {
  final boundary = GlobalKey();
  runApp(ColoredBox(
    color: const Color(0xFF000000),
    child: FittedBox(
      child: RepaintBoundary(
        key: boundary,
        child: SizedBox.fromSize(size: screenshotSize, child: AmperoApp(app: app, frameSize: screenshotSize)),
      ),
    ),
  ));

  await app.loadCatalog();
  if (app.catalog == null) {
    stderr.writeln('Screenshots need the effect catalog: ${app.catalogError}');
    exit(1);
  }
  // the real origin is a path on this computer (with the user's name in it): keep it out of the picture
  app.catalogOrigin = 'Ampero Editor';
  Directory(dir).createSync(recursive: true);

  Future<void> shot(String name) async {
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await WidgetsBinding.instance.endOfFrame;
    }
    final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await ro.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    stdout.writeln('saved $dir/$name.png');
  }

  await app.updateSettings((s) => s.language = 'en');
  await shot('en-connect');

  await app.startDemo(fresh: true);
  // the slot names arrive a moment after the demo starts
  for (var i = 0; i < 20 && app.presetNames.isEmpty; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  final slot = app.presetNames.indexWhere((n) => n.contains(_shownPreset));
  await app.openSlot(slot < 0 ? 0 : slot);
  app.selectModule('AMP');

  for (final code in screenshotLanguages) {
    await app.updateSettings((s) => s.language = code);
    await shot('$code-editor');
  }

  await app.updateSettings((s) => s.language = 'en');
  for (final t in uiThemes.skip(1)) {
    await app.updateSettings((s) => s.theme = t.id);
    await shot('theme-${t.id}');
  }
  await app.updateSettings((s) => s.theme = uiThemes.first.id);
  app.toggleLibrary();
  await shot('en-library');
  exit(0);
}
