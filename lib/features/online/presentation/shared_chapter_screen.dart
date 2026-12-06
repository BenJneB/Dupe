import 'dart:async';

import 'package:dupe/app/router.dart';
import 'package:dupe/app/widgets/form_helpers.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/features/online/data/share_handling.dart';
import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/chapter_share.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:dupe/features/online/presentation/online_labels.dart';
import 'package:dupe/features/online/presentation/share_routing.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A shared chapter to confirm: unknown address (new read, or an existing
/// one: the address pattern is then learnt), or a chapter missing, going
/// back or jumping far ahead.
class SharedChapterScreen extends ConsumerStatefulWidget {
  const new({required this.request, super.key});

  final ShareToConfirm request;

  @override
  ConsumerState<SharedChapterScreen> createState() => _State();
}

class _State extends ConsumerState<SharedChapterScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _chapter = TextEditingController(
    text: _page.chapter ?? '',
  );
  late final TextEditingController _title = TextEditingController(
    text: suggestedReadTitle(_page),
  );
  OnlineKind _kind = OnlineKind.manga;

  SharedPage get _page => widget.request.page;

  @override
  void dispose() {
    _chapter.dispose();
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final match = widget.request.match;
    final issue = widget.request.issue;
    final others = [
      for (final r
          in ref.watch(onlineReadsProvider).value ?? const <OnlineRead>[])
        if (r.id != match?.id) r,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.onlineShareTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_page.title case final title?)
              Text(title, style: theme.textTheme.titleMedium),
            if (_page.url case final url?)
              Text('$url', style: theme.textTheme.bodySmall),
            formGap,
            if (issue != null)
              Text(
                shareIssueText(
                  l10n,
                  issue,
                  chapter: _page.chapter,
                  last: match?.lastChapter,
                ),
                key: const Key('shareIssue'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            if (match == null) Text(l10n.onlineShareUnknown),
            formGap,
            FormText(
              fieldKey: const Key('shareChapter'),
              controller: _chapter,
              label: l10n.onlineFieldChapter,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty || chapterValue(v) != null
                  ? null
                  : l10n.onlineChapterInvalid,
            ),
            formGap,
            if (match != null)
              FilledButton(
                key: const Key('shareUpdate'),
                onPressed: () => unawaited(_apply(match)),
                child: Text(l10n.onlineShareUpdate(match.title)),
              )
            else
              ..._newRead(l10n),
            if (others.isNotEmpty) ...[
              ListSectionHeader(l10n.onlineShareOther),
              for (final r in others)
                ListTile(
                  key: ValueKey('shareTo-${r.id}'),
                  title: Text(r.title),
                  subtitle: Text(chapterLabel(l10n, r.lastChapter)),
                  onTap: () => unawaited(_apply(r)),
                ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _newRead(AppLocalizations l10n) => [
    FormText(
      fieldKey: const Key('shareTitle'),
      controller: _title,
      label: l10n.onlineFieldTitle,
      validator: (v) =>
          (v ?? '').trim().isEmpty ? l10n.onlineTitleRequired : null,
    ),
    formGap,
    FormDropdown<OnlineKind>(
      label: l10n.onlineFieldKind,
      value: _kind,
      items: {for (final k in OnlineKind.values) k: k.label(l10n)},
      onChanged: (k) => setState(() => _kind = k),
    ),
    formGap,
    FilledButton(
      key: const Key('shareCreate'),
      onPressed: () => unawaited(_create()),
      child: Text(l10n.onlineShareCreate),
    ),
  ];

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(onlineReadsRepositoryProvider);
    await _apply(
      repo.newRead(title: _title.text.trim(), kind: _kind),
      created: true,
    );
  }

  /// Only the chapter field is checked when updating a read.
  Future<void> _apply(OnlineRead read, {bool created = false}) async {
    final chapterOk =
        chapterValue(_chapter.text) != null || _chapter.text.trim().isEmpty;
    if (!chapterOk) {
      _form.currentState!.validate();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(onlineReadsRepositoryProvider);
    final chapter = _chapter.text.trim().replaceAll(',', '.');
    final after = await applySharedPage(
      repo,
      _page,
      read,
      chapter: chapter.isEmpty ? null : chapter,
    );
    if (!mounted) return;
    context.go(AppRoutes.onlineReads);
    // Undoing a creation deletes the new read.
    final before = created ? after.copyWith(deletedAt: repo.now()) : read;
    showReadUpdated(messenger, l10n, repo, before: before, after: after);
  }
}
