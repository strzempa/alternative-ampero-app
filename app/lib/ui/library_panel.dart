// Recipes from the library: search, filter by instrument, open for details and load.
import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import 'controls.dart';
import 'dialogs.dart';

class LibraryPanel extends StatefulWidget {
  const LibraryPanel({super.key, required this.app});
  final AppController app;

  @override
  State<LibraryPanel> createState() => _LibraryPanelState();
}

class _LibraryPanelState extends State<LibraryPanel> {
  String _query = '';
  String? _instrument;

  @override
  Widget build(BuildContext context) {
    final found = widget.app.library.search(query: _query.isEmpty ? null : _query, instrument: _instrument);
    return Container(
      color: Palette.background,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.s),
          child: Row(children: [
            SectionLabel(tr.libraryTitle),
            const Spacer(),
            Text('${found.length}', style: const TextStyle(color: Palette.textFaint, fontSize: 12)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
          child: TextField(
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: tr.searchHint),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.s),
          child: Wrap(spacing: Space.s, children: [
            for (final (label, value) in [(tr.all, null), (tr.guitar, 'guitar'), (tr.bass, 'bass')])
              PillButton(
                label: label,
                dense: true,
                style: _instrument == value ? PillStyle.primary : PillStyle.outline,
                onPressed: () => setState(() => _instrument = value),
              ),
          ]),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(Space.s),
            itemCount: found.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, i) => _RecipeTile(app: widget.app, recipe: found[i]),
          ),
        ),
      ]),
    );
  }
}

class _RecipeTile extends StatelessWidget {
  const _RecipeTile({required this.app, required this.recipe});
  final AppController app;
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final r = recipe;
    final hasCaptures = r.captures.isNotEmpty;
    final title = r.artist ?? r.band ?? r.name;
    return Material(
      color: Palette.surface,
      borderRadius: BorderRadius.circular(Sizes.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.radius),
        onTap: () => showRecipeDialog(context, app, r),
        child: Padding(
          padding: const EdgeInsets.all(Space.m),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (r.instrument == 'bass' ? Palette.assistant : Palette.accent).withAlpha(30),
              ),
              child: Text(r.instrument == 'bass' ? 'B' : 'G',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: r.instrument == 'bass' ? Palette.assistant : Palette.accent)),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${r.band != null && r.band != title ? '${r.band} · ' : ''}${r.era ?? ''}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Palette.textDim, fontSize: 12)),
              ]),
            ),
            if (app.userRecipeIds.contains(r.id))
              Padding(
                padding: const EdgeInsetsDirectional.only(start: Space.s),
                child: Text(tr.yours,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Palette.accent)),
              ),
            if (hasCaptures)
              Tooltip(
                message: tr.hasCaptures,
                child: const Padding(
                  padding: EdgeInsetsDirectional.only(start: Space.s),
                  child: Text('NAM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Palette.assistant)),
                ),
              ),
            IconButton(
              tooltip: tr.loadIntoOpen,
              icon: const Icon(Icons.download_rounded, size: 20, color: Palette.accent),
              onPressed: () => app.applyRecipe(r),
            ),
          ]),
        ),
      ),
    );
  }
}
