import 'dart:async';

import 'package:dupe/app/router.dart';
import 'package:dupe/app/widgets/form_helpers.dart';
import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/collection/presentation/providers/detail_providers.dart';
import 'package:dupe/features/collection/presentation/undo_delete.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:dupe/features/online/presentation/link_sheets.dart';
import 'package:dupe/features/online/presentation/online_labels.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Creates ([id] null) or edits an online read.
class OnlineReadFormScreen extends ConsumerStatefulWidget {
  const new({this.id, super.key});

  final String? id;

  @override
  ConsumerState<OnlineReadFormScreen> createState() => _FormState();
}

class _FormState extends ConsumerState<OnlineReadFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _chapter = TextEditingController();
  final _url = TextEditingController();
  final _notes = TextEditingController();
  OnlineRead? _read;

  OnlineReadsRepository get _repo => ref.read(onlineReadsRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final id = widget.id;
    final read = id == null ? _repo.newRead() : await _repo.get(id);
    if (!mounted || read == null) return;
    _title.text = read.title;
    _chapter.text = read.lastChapter ?? '';
    _url.text = read.lastUrl ?? '';
    _notes.text = read.notes ?? '';
    setState(() => _read = read);
  }

  @override
  void dispose() {
    for (final c in [_title, _chapter, _url, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _edit(OnlineRead Function(OnlineRead) change) =>
      setState(() => _read = change(_read!));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final read = _read;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? l10n.onlineAdd : l10n.onlineEdit),
        actions: [
          if (widget.id != null && read != null)
            IconButton(
              key: const Key('deleteOnlineRead'),
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => unawaited(_delete(read)),
            ),
          IconButton(
            key: const Key('saveOnlineRead'),
            tooltip: l10n.save,
            icon: const Icon(Icons.check),
            onPressed: read == null ? null : () => unawaited(_save()),
          ),
        ],
      ),
      body: read == null
          ? const SizedBox.shrink()
          : Form(key: _form, child: _fields(l10n, read)),
    );
  }

  Widget _fields(AppLocalizations l10n, OnlineRead read) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      FormText(
        fieldKey: const Key('onlineTitle'),
        controller: _title,
        label: l10n.onlineFieldTitle,
        validator: (v) =>
            (v ?? '').trim().isEmpty ? l10n.onlineTitleRequired : null,
      ),
      formGap,
      FormDropdown<OnlineKind>(
        label: l10n.onlineFieldKind,
        value: read.kind,
        items: {for (final k in OnlineKind.values) k: k.label(l10n)},
        onChanged: (k) => _edit((r) => r.copyWith(kind: k)),
      ),
      formGap,
      FormText(
        fieldKey: const Key('onlineChapter'),
        controller: _chapter,
        label: l10n.onlineFieldChapter,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (v) => (v ?? '').trim().isEmpty || chapterValue(v) != null
            ? null
            : l10n.onlineChapterInvalid,
      ),
      formGap,
      FormDropdown<OnlineStatus>(
        label: l10n.onlineFieldStatus,
        value: read.status,
        items: {for (final s in OnlineStatus.values) s: s.label(l10n)},
        onChanged: (s) => _edit((r) => r.copyWith(status: s)),
      ),
      formGap,
      FormText(
        controller: _url,
        label: l10n.onlineFieldUrl,
        keyboardType: TextInputType.url,
      ),
      formGap,
      FormText(controller: _notes, label: l10n.onlineFieldNotes, maxLines: 4),
      _SeriesTile(
        read: read,
        onChanged: (id) => _edit((r) => r.copyWith(seriesId: id)),
      ),
      ListTile(
        key: const Key('onlineMangaUpdates'),
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.onlineMangaUpdates),
        subtitle: Text(read.mangaUpdatesId ?? l10n.onlineMangaUpdatesNone),
        trailing: read.mangaUpdatesId == null
            ? const Icon(Icons.search)
            : IconButton(
                tooltip: l10n.clear,
                icon: const Icon(Icons.clear),
                onPressed: () => _edit(
                  (r) => r.copyWith(mangaUpdatesId: null, latestChapter: null),
                ),
              ),
        onTap: () => unawaited(_pickMangaUpdates()),
      ),
    ],
  );

  Future<void> _pickMangaUpdates() async {
    final picked = await pickMangaUpdatesSeries(context, ref, _title.text);
    if (picked == null || !mounted) return;
    _edit(
      (r) => r.copyWith(mangaUpdatesId: picked.sourceId, latestChapter: null),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final chapter = _chapter.text.trim().replaceAll(',', '.');
    final before = _read!;
    await _repo.save(
      before.copyWith(
        title: _title.text.trim(),
        lastChapter: chapter.isEmpty ? null : chapter,
        readAt: chapter != (before.lastChapter ?? '')
            ? _repo.now()
            : before.readAt,
        lastUrl: textOrNull(_url),
        notes: textOrNull(_notes),
      ),
    );
    if (mounted) context.go(AppRoutes.onlineReads);
  }

  Future<void> _delete(OnlineRead read) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    // Kept: "Annuler" comes after this screen is closed.
    final repo = _repo;
    await repo.delete(read);
    if (!mounted) return;
    context.go(AppRoutes.onlineReads);
    showUndoDelete(
      messenger,
      l10n,
      l10n.onlineDeleted,
      () => repo.restore(read),
    );
  }
}

/// Same series in the collection: its sheet then shows the progress.
class _SeriesTile extends ConsumerWidget {
  const new({required this.read, required this.onChanged});

  final OnlineRead read;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = read.seriesId;
    final series = id == null ? null : ref.watch(seriesByIdProvider(id)).value;
    return ListTile(
      key: const Key('onlineSeries'),
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.onlineSeriesLink),
      subtitle: Text(series?.title ?? l10n.onlineSeriesNone),
      trailing: const Icon(Icons.link),
      onTap: () async {
        final all = await ref.read(collectionRepositoryProvider).listSeries();
        if (!context.mounted) return;
        final picked = await pickCollectionSeries(context, all);
        if (picked != null) onChanged(picked.series?.id);
      },
    );
  }
}
