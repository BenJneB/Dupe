import 'package:flutter/foundation.dart';

/// A page shared from a reading site (PLAN_V6 phase 49): its address, its
/// title and the chapter read. Only what the user shared: the page itself
/// is never fetched.
@immutable
class SharedPage {
  const new({this.url, this.title, this.chapter});

  final Uri? url;
  final String? title;

  /// "105", "105.5"; null when neither the address nor the title has one.
  final String? chapter;

  /// The series part of [url] (see [seriesPatternOf]), learnt by a read.
  String? get pattern => switch (url) {
    final url? => seriesPatternOf(url),
    null => null,
  };
}

/// What a browser shares: the address in [text] (Chrome), sometimes after
/// the title ("Titre\nhttps://…"); the page title in [subject].
SharedPage parseChapterFromShare(String text, {String? subject}) {
  final link = RegExp(r'https?://\S+').firstMatch(text);
  final url = link == null ? null : Uri.tryParse(link.group(0)!);
  final rest = link == null
      ? text
      : text.replaceRange(link.start, link.end, '');
  final title = _nonBlank(subject) ?? _nonBlank(rest);
  final chapter =
      (url == null ? null : _chapterInUrl(url)) ??
      (title == null ? null : _chapterIn(title, last: false));
  return SharedPage(url: url, title: title, chapter: chapter);
}

/// "chapter-105", "chapitre-105-5", "ch.105", "c105", "Chapitre 105",
/// "Ep. 12", "episode_no=12": a number only after a chapter word, so that
/// years, seasons and ids in the address are never taken for one.
final _chapterWord = RegExp(
  r'(?<![\p{L}\d])(?:chapitre|chapter|chap|ch|c|[eé]pisode|[eé]p)(?:_?no)?'
  r'(?:\s*[.:#=_-]\s*|\s+|)'
  r'(\d{1,5})'
  r'(?:[.,](\d{1,2})(?!\d)|-(\d)(?=$|[/?#&]))?'
  r'(?!\d)',
  caseSensitive: false,
  unicode: true,
);

String? _chapterInUrl(Uri url) =>
    _chapterIn(_decoded(url.path), last: true) ??
    _chapterIn(_decoded(url.query), last: true);

String? _chapterIn(String text, {required bool last}) {
  final matches = _chapterWord.allMatches(text);
  if (matches.isEmpty) return null;
  return _number(last ? matches.last : matches.first);
}

String _number(RegExpMatch m) {
  final whole = int.parse(m.group(1)!).toString();
  final decimals = (m.group(2) ?? m.group(3) ?? '').replaceFirst(
    RegExp(r'0+$'),
    '',
  );
  return decimals.isEmpty ? whole : '$whole.$decimals';
}

/// "site.com/manga/one-piece" for every chapter of One Piece on that site:
/// the host (without "www."), then the path up to the chapter (and what
/// precedes the chapter word in its segment: "one-piece-chapter-12").
/// Null when the address has no chapter number.
String? seriesPatternOf(Uri url) {
  final host = url.host.toLowerCase().replaceFirst(RegExp(r'^(www|m)\.'), '');
  if (host.isEmpty) return null;
  final segments = [
    for (final s in url.pathSegments)
      if (s.isNotEmpty) _decoded(s).toLowerCase(),
  ];
  for (var i = segments.length - 1; i >= 0; i--) {
    final match = _chapterWord.allMatches(segments[i]).lastOrNull;
    if (match == null) continue;
    final prefix = _trimSeparators(segments[i].substring(0, match.start));
    return [host, ...segments.take(i), ?_nonBlank(prefix)].join('/');
  }
  // Chapter in the query only ("read.php?serie=abc&chapter=12"): the whole
  // path and the other parameters name the series.
  final params = Map.of(url.queryParameters)
    ..removeWhere((k, v) => _chapterWord.hasMatch('$k=$v'));
  if (params.length == url.queryParameters.length) return null;
  final query = (params.keys.toList()..sort())
      .map((k) => '$k=${params[k]}')
      .join('&');
  return [host, ...segments, if (query.isNotEmpty) '?$query'].join('/');
}

/// Title for a new read: the shared title before its chapter, else the
/// series part of the address ("one-piece" → "One piece").
String suggestedReadTitle(SharedPage page) {
  final title = page.title;
  if (title != null) {
    final m = _chapterWord.firstMatch(title);
    final before = _trimSeparators(
      m == null
          ? title.split(RegExp(r'\s[|–—]\s')).first
          : title.substring(0, m.start),
    );
    if (before.isNotEmpty) return before;
  }
  final last = page.pattern?.split('/').last;
  if (last == null || last.contains('.')) return title ?? '';
  final words = last.replaceAll(RegExp('[-_]+'), ' ').trim();
  if (words.isEmpty) return title ?? '';
  return words[0].toUpperCase() + words.substring(1);
}

String _trimSeparators(String s) =>
    s.replaceAll(RegExp(r'^[\s\-–—|:·,_.]+|[\s\-–—|:·,_.]+$'), '');

String? _nonBlank(String? s) {
  final t = s?.trim();
  return t == null || t.isEmpty ? null : t;
}

String _decoded(String s) {
  try {
    return Uri.decodeComponent(s);
  } on Object {
    return s;
  }
}
