import 'package:dupe/features/online/domain/chapter_rules.dart';
import 'package:dupe/features/online/domain/online_read.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final at = DateTime.utc(2026, 12, 6);
  OnlineRead read({String? last, String? latest, String? pattern}) =>
      OnlineRead(
        id: 'r',
        createdAt: at,
        updatedAt: at,
        title: 'X',
        lastChapter: last,
        latestChapter: latest,
        urlPattern: pattern,
      );

  test('checkAdvance: the next chapters need no question', () {
    expect(checkAdvance('105', '106'), isNull);
    expect(checkAdvance('105', '105.5'), isNull);
    expect(checkAdvance('105', '105'), isNull);
    expect(checkAdvance(null, '300'), isNull);
    expect(checkAdvance('100', '120'), isNull);
  });

  test('checkAdvance: missing, backwards or more than 20 ahead', () {
    expect(checkAdvance('105', null), ShareIssue.noChapter);
    expect(checkAdvance('105', '104'), ShareIssue.backwards);
    expect(checkAdvance('100', '121'), ShareIssue.bigJump);
  });

  test('nextChapter', () {
    expect(nextChapter(null), '1');
    expect(nextChapter('105'), '106');
    expect(nextChapter('105.5'), '106');
    expect(nextChapter('12,5'), '13');
  });

  test('chaptersBehind', () {
    expect(chaptersBehind(read(last: '100')), isNull);
    expect(chaptersBehind(read(last: '100', latest: '138')), 38);
    expect(chaptersBehind(read(last: '140', latest: '138')), 0);
    expect(chaptersBehind(read(latest: '5')), 5);
  });

  test('readOfPattern', () {
    final reads = [read(pattern: 'a.com/x'), read(pattern: 'b.com/y')];
    expect(readOfPattern(reads, 'b.com/y'), reads[1]);
    expect(readOfPattern(reads, 'c.com/z'), isNull);
    expect(readOfPattern(reads, null), isNull);
  });
}
