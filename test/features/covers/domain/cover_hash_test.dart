import 'dart:io';
import 'dart:typed_data';

import 'package:dupe/features/covers/domain/cover_hash.dart';
import 'package:flutter_test/flutter_test.dart';

/// Real covers (curl, 2026-12-06): the image Google Books and Open Library
/// serve for the same ISBN. Same cover for the first three, another edition
/// for the last two (Tintin re-edition / original, Folio old / new).
const _same = ['9782070411702', '9782070541270', '9782253151340'];
const _different = ['9782203001107', '9782070413119'];

Uint8List _cover(String name) =>
    File('test/fixtures/covers/$name.jpg').readAsBytesSync();

int _hash(String name) => coverHashSync(_cover(name))!;

void main() {
  test('the same cover from both sources is recognized', () {
    for (final isbn in _same) {
      final d = hashDistance(_hash('google_$isbn'), _hash('openlibrary_$isbn'));
      expect(d, lessThanOrEqualTo(sameCoverMaxDistance), reason: isbn);
    }
  });

  test('other covers are never taken for one another', () {
    for (final isbn in _different) {
      final d = hashDistance(_hash('google_$isbn'), _hash('openlibrary_$isbn'));
      expect(d, greaterThan(sameCoverMaxDistance * 3 ~/ 2), reason: isbn);
    }
    final all = [
      for (final isbn in [..._same, ..._different]) ...[
        'google_$isbn',
        'openlibrary_$isbn',
      ],
      'google_placeholder',
    ];
    for (var i = 0; i < all.length; i++) {
      for (var j = i + 1; j < all.length; j++) {
        if (all[i].split('_').last == all[j].split('_').last) continue;
        final d = hashDistance(_hash(all[i]), _hash(all[j]));
        expect(
          d,
          greaterThan(sameCoverMaxDistance),
          reason: '${all[i]} ${all[j]}',
        );
      }
    }
  });

  test('keys round-trip, other keys are ignored', () {
    for (final isbn in _same) {
      final h = _hash('google_$isbn');
      expect(hashOfKey(coverHashKey(h)), h);
      expect(coverHashKey(h), hasLength(coverHashPrefix.length + 16));
    }
    expect(hashOfKey('ol:id:12345'), isNull);
    expect(hashOfKey('dhash:xyz'), isNull);
    final refused = ['gb:abc', coverHashKey(_hash('google_${_same.first}'))];
    expect(matchesRefused(refused, _hash('openlibrary_${_same.first}')), true);
    expect(matchesRefused(refused, _hash('openlibrary_${_same.last}')), false);
  });

  test('not an image: no fingerprint', () async {
    expect(coverHashSync(Uint8List.fromList([1, 2, 3])), isNull);
    expect(await coverHash(_cover('google_${_same.first}')), isNotNull);
  });
}
