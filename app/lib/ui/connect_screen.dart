// Not connected: find the catalog, then connect the pedal or open the demo.
import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import 'controls.dart';
import 'tools_dialogs.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key, required this.app});
  final AppController app;

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _path = TextEditingController();
  bool _starting = false;

  @override
  void dispose() {
    _path.dispose();
    super.dispose();
  }

  Future<void> _demo() async {
    setState(() => _starting = true);
    await widget.app.startDemo();
    if (mounted) setState(() => _starting = false);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final ready = app.catalog != null;
    return Stack(children: [
      Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.xxl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const _Brand(),
              const SizedBox(height: Space.xxl),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SectionLabel(tr.pedal),
                  const SizedBox(height: Space.s),
                  Text(tr.pedalUsb, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: Space.xs),
                  Text(tr.pedalReady, style: TextStyle(color: Palette.textDim, height: 1.4)),
                  if (app.pedalError != null) ...[
                    const SizedBox(height: Space.s),
                    Text(app.pedalError!, style: TextStyle(color: Palette.warn, height: 1.4)),
                  ],
                  const SizedBox(height: Space.l),
                  Wrap(spacing: Space.m, runSpacing: Space.m, children: [
                    PillButton(
                      label: app.connectingPedal ? tr.connecting : tr.connect,
                      icon: Icons.usb,
                      style: PillStyle.primary,
                      onPressed: ready && !app.connectingPedal && !_starting ? app.connectPedal : null,
                    ),
                    PillButton(
                      label: tr.diagnostics,
                      icon: Icons.troubleshoot_rounded,
                      onPressed: () => showDiagnosticsDialog(context, app),
                    ),
                    PillButton(
                      label: _starting ? tr.openingDemo : tr.demo,
                      icon: Icons.play_arrow_rounded,
                      style: PillStyle.outline,
                      onPressed: ready && !_starting ? _demo : null,
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: Space.l),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SectionLabel(tr.catalogTitle),
                  const SizedBox(height: Space.s),
                  if (app.loadingCatalog)
                    Row(children: [
                      const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: Space.m),
                      Text(tr.readingCatalog),
                    ])
                  else if (ready)
                    Row(children: [
                      Led(on: true, color: Palette.assistant),
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: Text(tr.catalogInfo(app.catalog!.algorithms.length, app.catalogOrigin ?? ''),
                            style: TextStyle(color: Palette.textDim)),
                      ),
                    ])
                  else ...[
                    Text(app.catalogError ?? tr.noCatalog, style: TextStyle(color: Palette.warn)),
                    const SizedBox(height: Space.m),
                    Text(tr.catalogHelp, style: TextStyle(color: Palette.textDim, height: 1.4)),
                    const SizedBox(height: Space.m),
                    Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _path,
                          decoration: InputDecoration(
                              hintText: Platform.isWindows
                                  ? r'C:\Program Files\Hotone\Ampero Editor\File'
                                  : '/Library/Application Support/Hotone/Ampero Editor/File'),
                          onSubmitted: (v) => app.loadCatalog(path: v),
                        ),
                      ),
                      const SizedBox(width: Space.m),
                      PillButton(label: tr.load, onPressed: () => app.loadCatalog(path: _path.text)),
                    ]),
                  ],
                ]),
              ),
              const SizedBox(height: Space.l),
              Text(tr.libraryFooter(app.library.recipes.length),
                  textAlign: TextAlign.center, style: TextStyle(color: Palette.textFaint, fontSize: 12)),
            ]),
          ),
        ),
      ),
      PositionedDirectional(
        top: Space.m,
        end: Space.m,
        child: IconButton(
          tooltip: tr.menuSettings,
          icon: Icon(Icons.settings_outlined, color: Palette.textDim),
          onPressed: () => showSettingsDialog(context, app),
        ),
      ),
    ]);
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              Color.lerp(Palette.accent, Colors.white, 0.45)!,
              Palette.accent,
              Color.lerp(Palette.accent, Colors.black, 0.55)!,
            ], stops: const [0, 0.45, 1]),
            boxShadow: Palette.glow ? [BoxShadow(color: Palette.accent.withAlpha(110), blurRadius: 32, spreadRadius: 2)] : null,
          ),
          child: Icon(Icons.graphic_eq_rounded, color: Palette.onAccent, size: 32),
        ),
        const SizedBox(height: Space.l),
        const Text('Alternative Ampero App', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
        const SizedBox(height: Space.xs),
        Text(tr.appSubtitle, style: TextStyle(color: Palette.textDim)),
      ]);
}
