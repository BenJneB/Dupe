import 'package:dupe/features/online/domain/chapter_share.dart';
import 'package:flutter_test/flutter_test.dart';

String? chapterOf(String text, {String? subject}) =>
    parseChapterFromShare(text, subject: subject).chapter;

void main() {
  group('parseChapterFromShare: the chapter', () {
    test('in the address', () {
      expect(chapterOf('https://site.com/manga/one-piece/chapter-105/'), '105');
      expect(
        chapterOf('https://site.fr/lecture/dandadan/chapitre-105-5'),
        '105.5',
      );
      expect(chapterOf('https://site.com/read/solo-leveling/ch.105'), '105');
      expect(chapterOf('https://site.com/title/12345/c105'), '105');
      expect(chapterOf('https://site.com/one-piece-chapter-1105.html'), '1105');
      expect(chapterOf('https://site.com/x/chapter_007/'), '7');
      expect(chapterOf('https://site.com/x/chapter-12.5'), '12.5');
    });

    test('in the query (webtoon viewers)', () {
      expect(
        chapterOf(
          'https://www.webtoons.com/fr/fantasy/titre/episode-12/viewer'
          '?title_no=1234&episode_no=12',
        ),
        '12',
      );
      expect(chapterOf('https://site.com/read.php?serie=abc&chapter=33'), '33');
    });

    test('in the title when the address has none', () {
      expect(
        chapterOf(
          'https://site.com/r/8f3a2',
          subject: 'One Piece Chapitre 105',
        ),
        '105',
      );
      expect(
        chapterOf('https://s.com/v/1', subject: 'Tower of God - Ep. 12'),
        '12',
      );
      expect(chapterOf('Solo Leveling Ch.200\nhttps://s.com/a'), '200');
      expect(
        chapterOf('https://s.com/a', subject: 'Épisode 3 – Le retour'),
        '3',
      );
    });

    test('the address wins over the title', () {
      expect(
        chapterOf('https://s.com/x/chapter-10', subject: 'X Chapter 9'),
        '10',
      );
    });

    test('never a year, a season or an id', () {
      expect(chapterOf('https://site.com/manga/12345/one-piece-2023'), isNull);
      expect(
        chapterOf('https://s.com/s2/x', subject: 'Saison 2 (2024)'),
        isNull,
      );
      expect(chapterOf('https://s.com/title/987654/read'), isNull);
      expect(
        chapterOf('https://s.com/x', subject: 'Le tome 3 de Marc 12'),
        isNull,
      );
      expect(chapterOf('https://s.com/chapter/123456'), isNull);
      expect(chapterOf('https://s.com/topic-12/repeat-5'), isNull);
    });

    test('a season before the episode', () {
      expect(chapterOf('https://s.com/x/season-2-episode-5'), '5');
      expect(chapterOf('https://s.com/a', subject: 'S2 Ep 5'), '5');
    });

    test('address and title kept', () {
      final page = parseChapterFromShare(
        'https://site.com/a/chapter-1',
        subject: ' Titre ',
      );
      expect(page.url.toString(), 'https://site.com/a/chapter-1');
      expect(page.title, 'Titre');
      final bare = parseChapterFromShare('juste du texte');
      expect(
        (bare.url, bare.title, bare.chapter),
        (null, 'juste du texte', null),
      );
    });
  });

  group('seriesPatternOf', () {
    String? pattern(String url) => seriesPatternOf(Uri.parse(url));

    test('same series, other chapters: same pattern', () {
      final a = pattern('https://www.site.com/manga/one-piece/chapter-105/');
      expect(a, 'site.com/manga/one-piece');
      expect(pattern('https://site.com/manga/one-piece/chapter-106'), a);
      expect(pattern('https://m.site.com/manga/one-piece/chapter-106.5/'), a);
      expect(pattern('https://site.com/manga/naruto/chapter-106'), isNot(a));
    });

    test('chapter in the slug, in a viewer, in the query', () {
      expect(pattern('https://s.com/one-piece-chapter-12'), 's.com/one-piece');
      expect(
        pattern(
          'https://www.webtoons.com/fr/fantasy/titre/episode-12/viewer'
          '?title_no=1234&episode_no=12',
        ),
        'webtoons.com/fr/fantasy/titre',
      );
      expect(
        pattern('https://s.com/read.php?chapter=3&serie=abc'),
        's.com/read.php/?serie=abc',
      );
    });

    test('no chapter, no pattern', () {
      expect(pattern('https://s.com/title/987654'), isNull);
    });
  });

  test('suggestedReadTitle', () {
    SharedPage page(String url, [String? title]) =>
        parseChapterFromShare(url, subject: title);
    expect(
      suggestedReadTitle(
        page('https://s.com/x/chapter-1', 'One Piece - Chapitre 1 | Site'),
      ),
      'One Piece',
    );
    expect(
      suggestedReadTitle(page('https://s.com/manga/solo-leveling/chapter-3')),
      'Solo leveling',
    );
    expect(
      suggestedReadTitle(page('https://s.com/a/b', 'Titre | Site')),
      'Titre',
    );
  });
}
