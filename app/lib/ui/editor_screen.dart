// Connected: top bar, preset list on the left, the open preset in the middle, the library on
// the right when open.
import 'dart:async';

import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import 'block_panel.dart';
import 'chain_view.dart';
import 'controls.dart';
import 'dialogs.dart';
import 'library_panel.dart';
import 'tools_dialogs.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.app});
  final AppController app;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  StreamSubscription<String>? _messages;
  String? _shownCode;

  AppController get app => widget.app;

  @override
  void initState() {
    super.initState();
    _messages = app.messages.listen((m) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), duration: const Duration(seconds: 5)));
    });
    app.mcp.addListener(_onMcp);
  }

  @override
  void dispose() {
    _messages?.cancel();
    app.mcp.removeListener(_onMcp);
    super.dispose();
  }

  /// The assistant asked to save: show the code the player reads back to it.
  void _onMcp() {
    final code = app.mcp.pendingCode;
    if (code == null || code == _shownCode || !mounted) {
      if (code == null) _shownCode = null;
      return;
    }
    _shownCode = code;
    showSaveCodeDialog(context, app);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, meta: true): () => saveWithConfirm(context, app),
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => saveWithConfirm(context, app),
        const SingleActivator(LogicalKeyboardKey.keyL, meta: true): app.toggleLibrary,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): app.undo,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true): app.redo,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): app.undo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): app.redo,
      },
      child: Focus(
        autofocus: true,
        child: Column(children: [
          _TopBar(app: app),
          const Divider(height: 1),
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(width: Sizes.presetList, child: _PresetList(app: app)),
              const VerticalDivider(width: 1),
              Expanded(child: _Main(app: app)),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: app.libraryOpen ? Sizes.libraryPanel : 0,
                child: app.libraryOpen
                    ? Row(children: [
                        const VerticalDivider(width: 1),
                        Expanded(child: LibraryPanel(app: app)),
                      ])
                    : null,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ top bar

class _TopBar extends StatelessWidget {
  const _TopBar({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: Sizes.topBar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          child: Row(children: [
            const Icon(Icons.graphic_eq_rounded, color: Palette.accent),
            if (MediaQuery.sizeOf(context).width > 1150) ...[
              const SizedBox(width: Space.s),
              const Text('Alternative Ampero', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ],
            const SizedBox(width: Space.l),
            _StatusPill(
              led: Palette.accent,
              text: app.mode == ConnectionMode.demo ? tr.demoStatus : (app.device?.description ?? ''),
            ),
            const SizedBox(width: Space.m),
            _Tempo(app: app),
            const Spacer(),
            ListenableBuilder(
              listenable: app.mcp,
              builder: (context, _) => Row(children: [
                Tooltip(
                  message: app.mcp.running ? tr.mcpOnTooltip(app.mcp.url) : tr.mcpOffTooltip,
                  child: GestureDetector(
                    onTap: () => app.setMcp(!app.mcp.running),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: _StatusPill(
                        led: app.mcp.running ? Palette.assistant : null,
                        text: app.mcp.running ? tr.mcpOn(app.mcp.port) : tr.mcpOff,
                        color: app.mcp.running ? Palette.assistant : Palette.textDim,
                      ),
                    ),
                  ),
                ),
                if (MediaQuery.sizeOf(context).width > 1000)
                IconButton(
                  tooltip: tr.howToConnectClaude,
                  icon: const Icon(Icons.info_outline_rounded, size: 20, color: Palette.textDim),
                  onPressed: () => showMcpDialog(context, app),
                ),
              ]),
            ),
            const SizedBox(width: Space.s),
            PillButton(
              label: tr.library,
              icon: Icons.library_music_outlined,
              dense: true,
              style: app.libraryOpen ? PillStyle.primary : PillStyle.outline,
              tooltip: '⌘L',
              onPressed: app.toggleLibrary,
            ),
            _MoreMenu(app: app),
            if (MediaQuery.sizeOf(context).width > 1000)
              PillButton(label: tr.disconnect, dense: true, style: PillStyle.ghost, onPressed: app.disconnect)
            else
              IconButton(
                tooltip: tr.disconnect,
                icon: const Icon(Icons.usb_off_rounded, size: 20, color: Palette.textDim),
                onPressed: app.disconnect,
              ),
          ]),
        ),
      );
}

enum _More { exportFile, importFile, helix, recipe, settings }

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.app});
  final AppController app;

  void _choose(BuildContext context, _More v) {
    switch (v) {
      case _More.exportFile:
        app.exportPreset();
      case _More.importFile:
        showImportPresetDialog(context, app);
      case _More.helix:
        showHelixDialog(context, app);
      case _More.recipe:
        showSaveRecipeDialog(context, app);
      case _More.settings:
        showSettingsDialog(context, app);
    }
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<_More>(
        tooltip: tr.more,
        color: Palette.surfaceHigher,
        icon: const Icon(Icons.more_horiz_rounded, color: Palette.textDim),
        onSelected: (v) => _choose(context, v),
        itemBuilder: (_) => [
          _item(_More.exportFile, Icons.upload_file_rounded, tr.menuExport),
          _item(_More.importFile, Icons.file_open_outlined, tr.menuImport),
          _item(_More.helix, Icons.swap_horiz_rounded, tr.menuHelix),
          const PopupMenuDivider(),
          _item(_More.recipe, Icons.bookmark_add_outlined, tr.menuSaveRecipe),
          const PopupMenuDivider(),
          _item(_More.settings, Icons.settings_outlined, tr.menuSettings),
        ],
      );

  PopupMenuItem<_More> _item(_More v, IconData icon, String label) => PopupMenuItem(
        value: v,
        child: Row(children: [
          Icon(icon, size: 18, color: Palette.textDim),
          const SizedBox(width: Space.m),
          Text(label),
        ]),
      );
}

/// Global tempo: scroll to change, TAP to tap it in.
class _Tempo extends StatelessWidget {
  const _Tempo({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsetsDirectional.only(start: Space.m, end: 4),
        height: 32,
        decoration: const ShapeDecoration(
          color: Palette.surface,
          shape: StadiumBorder(side: BorderSide(color: Palette.line)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Tooltip(
            message: tr.bpmTooltip,
            child: Listener(
              onPointerSignal: (e) {
                if (e is PointerScrollEvent) app.setBpm(app.bpm + (e.scrollDelta.dy < 0 ? 1 : -1));
              },
              child: Text('${app.bpm} BPM',
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()])),
            ),
          ),
          const SizedBox(width: Space.s),
          Tooltip(
            message: tr.tapTooltip,
            child: Material(
              color: Palette.accent.withAlpha(36),
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: app.tap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 4),
                  child: Text(tr.tap,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w800, color: Palette.accent, letterSpacing: 1)),
                ),
              ),
            ),
          ),
        ]),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, this.led, this.color = Palette.text});
  final String text;
  final Color? led;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 6),
        decoration: ShapeDecoration(
          color: Palette.surface,
          shape: StadiumBorder(side: BorderSide(color: led ?? Palette.line)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Led(on: led != null, color: led ?? Palette.ledOff, size: 8),
          const SizedBox(width: Space.s),
          Text(text, style: TextStyle(fontSize: 12.5, color: color, fontWeight: FontWeight.w600)),
        ]),
      );
}

// ------------------------------------------------------------------ preset list

class _PresetList extends StatelessWidget {
  const _PresetList({required this.app});
  final AppController app;

  Future<void> _open(BuildContext context, int slot) async {
    final p = app.preset;
    if (p == null || p.slot == slot) return;
    if (p.unsaved && !await confirmDiscard(context, p.name)) return;
    await app.openSlot(slot);
  }

  @override
  Widget build(BuildContext context) {
    final open = app.preset?.slot;
    return Container(
      color: Palette.background,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.s),
          child: SectionLabel(tr.presets),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: Space.s),
            itemCount: app.presetNames.length,
            itemExtent: 40,
            itemBuilder: (context, i) {
              final selected = i == open;
              final unsaved = selected && (app.preset?.unsaved ?? false);
              final name = selected ? app.preset!.name : app.presetNames[i];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Material(
                  color: selected ? Palette.surfaceHigh : Colors.transparent,
                  shape: StadiumBorder(side: BorderSide(color: selected ? Palette.accent : Colors.transparent)),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => _open(context, i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.m),
                      child: Row(children: [
                        SizedBox(
                          width: app.mode == ConnectionMode.pedal ? 52 : 28,
                          child: Text(app.slotLabel(i),
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: selected ? Palette.accent : Palette.textFaint,
                                  fontFeatures: const [FontFeature.tabularFigures()])),
                        ),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: PresetName(name,
                                badgeSize: 16,
                                style: TextStyle(color: name == 'Empty' ? Palette.textFaint : Palette.text)),
                          ),
                        ),
                        if (unsaved) const Led(on: true, color: Palette.warn, size: 7),
                      ]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

// ------------------------------------------------------------------ main column

class _Main extends StatelessWidget {
  const _Main({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final p = app.preset;
    if (p == null) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.all(Space.xl), children: [
      _PresetStrip(app: app, preset: p),
      const SizedBox(height: Space.l),
      Panel(padding: const EdgeInsets.symmetric(vertical: Space.l), child: ChainView(app: app)),
      const SizedBox(height: Space.l),
      BlockPanel(app: app, module: app.selectedModule),
    ]);
  }
}

class _PresetStrip extends StatefulWidget {
  const _PresetStrip({required this.app, required this.preset});
  final AppController app;
  final PresetState preset;

  @override
  State<_PresetStrip> createState() => _PresetStripState();
}

class _PresetStripState extends State<_PresetStrip> {
  bool _editing = false;
  late final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _commit() {
    final v = _name.text.trim();
    if (v.isNotEmpty && v != widget.preset.name) widget.app.rename(v);
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.preset;
    return Panel(
      child: Row(children: [
        Container(
          width: 64,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Palette.background,
            borderRadius: BorderRadius.circular(Sizes.radiusSmall),
            border: Border.all(color: Palette.line),
          ),
          child: Text(widget.app.slotLabel(p.slot),
              style: TextStyle(
                  fontSize: widget.app.mode == ConnectionMode.pedal ? 17 : 28,
                  fontWeight: FontWeight.w800,
                  color: Palette.accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  shadows: const [Shadow(color: Color(0x99FFB547), blurRadius: 12)])),
        ),
        const SizedBox(width: Space.l),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionLabel(tr.preset),
            const SizedBox(height: 2),
            if (_editing)
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _name,
                  autofocus: true,
                  maxLength: 16,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(counterText: ''),
                  onSubmitted: (_) => _commit(),
                  onTapOutside: (_) => _commit(),
                ),
              )
            else
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => setState(() {
                  _name.text = p.name;
                  _editing = true;
                }),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(
                    child: PresetName(p.name, badgeSize: 24, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: Space.s),
                  const Icon(Icons.edit_outlined, size: 16, color: Palette.textFaint),
                ]),
              ),
          ]),
        ),
        IconButton(
          tooltip: '${tr.undo} (⌘Z)',
          icon: const Icon(Icons.undo_rounded),
          color: Palette.textDim,
          onPressed: widget.app.canUndo ? widget.app.undo : null,
        ),
        IconButton(
          tooltip: '${tr.redo} (⇧⌘Z)',
          icon: const Icon(Icons.redo_rounded),
          color: Palette.textDim,
          onPressed: widget.app.canRedo ? widget.app.redo : null,
        ),
        const SizedBox(width: Space.s),
        if (p.unsaved) ...[
          Tooltip(message: tr.unsaved, child: const Led(on: true, color: Palette.warn, size: 8)),
          if (MediaQuery.sizeOf(context).width > 1100) ...[
            const SizedBox(width: Space.s),
            Text(tr.unsaved, style: const TextStyle(color: Palette.warn, fontWeight: FontWeight.w600, fontSize: 12.5)),
          ],
          const SizedBox(width: Space.m),
          if (MediaQuery.sizeOf(context).width > 1100)
            PillButton(label: tr.discardChanges, style: PillStyle.ghost, onPressed: widget.app.revert)
          else
            IconButton(
              tooltip: tr.discardChanges,
              icon: const Icon(Icons.restore_rounded),
              color: Palette.textDim,
              onPressed: widget.app.revert,
            ),
          const SizedBox(width: Space.s),
        ],
        PillButton(
          label: tr.save,
          icon: Icons.save_outlined,
          style: p.unsaved ? PillStyle.primary : PillStyle.outline,
          tooltip: tr.saveTooltip(widget.app.slotLabel(p.slot)),
          onPressed: p.unsaved ? () => saveWithConfirm(context, widget.app) : null,
        ),
      ]),
    );
  }
}
