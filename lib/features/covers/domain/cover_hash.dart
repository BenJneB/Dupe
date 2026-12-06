import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Prefix of a content fingerprint among an item's `refusedCovers` keys
/// (the other keys are `coverImageKey`s, which never start with it).
const coverHashPrefix = 'dhash:';

/// Hamming distance under which two fingerprints are the same picture
/// (tuned on real Google Books / Open Library pairs: same cover 0-7 bits,
/// different covers 20 bits and more, see `cover_hash_test.dart`).
const sameCoverMaxDistance = 10;

/// Perceptual fingerprint (dHash, 64 bits) of an image's content: the same
/// cover served by two sources (other size, crop margin, compression) gives
/// close fingerprints, unlike its URLs. Null when [bytes] is not an image.
int? coverHashSync(Uint8List bytes) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } on Object {
    return null;
  }
  if (decoded == null || decoded.width < 8 || decoded.height < 8) return null;
  final small = img.copyResize(
    img.grayscale(_trimmed(decoded)),
    width: 9,
    height: 8,
    interpolation: img.Interpolation.average,
  );
  var hash = 0;
  for (var y = 0; y < 8; y++) {
    for (var x = 0; x < 8; x++) {
      final left = small.getPixel(x, y).luminance;
      final right = small.getPixel(x + 1, y).luminance;
      hash = (hash << 1) | (left < right ? 1 : 0);
    }
  }
  return hash;
}

/// [coverHashSync] in an isolate (decoding a cover takes a few ms).
Future<int?> coverHash(Uint8List bytes) =>
    Isolate.run(() => coverHashSync(bytes));

/// Number of differing bits.
int hashDistance(int a, int b) {
  var x = a ^ b;
  var n = 0;
  while (x != 0) {
    x &= x - 1;
    n++;
  }
  return n;
}

/// The `refusedCovers` key of [hash].
String coverHashKey(int hash) {
  String half(int v) => (v & 0xffffffff).toRadixString(16).padLeft(8, '0');
  return '$coverHashPrefix${half(hash >> 32)}${half(hash)}';
}

/// The fingerprint of a `refusedCovers` key, null for another kind of key.
int? hashOfKey(String key) {
  if (!key.startsWith(coverHashPrefix)) return null;
  final hex = key.substring(coverHashPrefix.length);
  if (hex.length != 16) return null;
  final high = int.tryParse(hex.substring(0, 8), radix: 16);
  final low = int.tryParse(hex.substring(8), radix: 16);
  if (high == null || low == null) return null;
  return (high << 32) | low;
}

/// Whether [hash] is close to one of the fingerprints among [keys].
bool matchesRefused(Iterable<String> keys, int hash) => keys.any((k) {
  final refused = hashOfKey(k);
  return refused != null && hashDistance(refused, hash) <= sameCoverMaxDistance;
});

/// [image] without its uniform margin (a white or black frame some sources
/// add around the cover), so that both versions compare on the same area.
img.Image _trimmed(img.Image image) {
  final box = img.findTrim(image, mode: img.TrimMode.topLeftColor);
  final w = box[2];
  final h = box[3];
  if (w < image.width ~/ 2 || h < image.height ~/ 2) return image;
  if (w == image.width && h == image.height) return image;
  return img.copyCrop(image, x: box[0], y: box[1], width: w, height: h);
}
