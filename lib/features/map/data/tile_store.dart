import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../core/config/app_config.dart';

/// Map tiles, kept on the phone within the rules of their provider.
///
///  * The public OpenStreetMap server (the default) allows an ordinary cache of
///    tiles that were looked at, and forbids offline use and bulk downloads. A
///    tile is then kept for 7 days at most and nothing is fetched in advance.
///  * A provider that permits offline use is declared with `TILE_OFFLINE=true`.
///    Tiles are then served without a network, whatever their age, and an area
///    can be saved. The total stays under [maxBytes].
class TileStore {
  TileStore({required this.config, required this.directory, Dio? dio, DateTime Function()? now})
      : _now = now ?? DateTime.now,
        _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 12),
              responseType: ResponseType.bytes,
              headers: {HttpHeaders.userAgentHeader: userAgent},
            ));

  static const userAgent = 'Missiora/1.0 (tn.devdhia.missiora)';
  static const osmUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const osmLifetime = Duration(days: 7);

  /// The strictest published limit we know of (Stadia Maps: 100 MB a device).
  static const maxBytes = 95 * 1024 * 1024;
  static const maxAreaTiles = 600;

  final AppConfig config;
  final Directory directory;
  final Dio _dio;
  final DateTime Function() _now;
  final Map<String, Future<Uint8List?>> _running = {};
  int? _size;
  Future<void> _accounting = Future.value();

  bool get offlineAllowed => config.tileUrl.isNotEmpty && config.tileOffline;

  String get attribution => config.tileUrl.isEmpty || config.tileAttribution.isEmpty
      ? '© OpenStreetMap contributors'
      : config.tileAttribution;

  String urlFor(int z, int x, int y) => (config.tileUrl.isEmpty ? osmUrl : config.tileUrl)
      .replaceAll('{z}', '$z')
      .replaceAll('{x}', '$x')
      .replaceAll('{y}', '$y');

  /// Null when the tile is neither stored nor reachable.
  Future<Uint8List?> tile(int z, int x, int y) {
    final url = urlFor(z, x, y);
    return _running[url] ??= _load(url).whenComplete(() {
      // Not an arrow: returning the removed future would make it wait for itself.
      _running.remove(url);
    });
  }

  Future<Uint8List?> _load(String url) async {
    final file = _fileFor(url);
    Uint8List? stored;
    if (await file.exists()) {
      final age = _now().difference(await file.lastModified());
      if (age < osmLifetime) return file.readAsBytes();
      if (offlineAllowed) stored = await file.readAsBytes();
    }
    return await _download(url, file) ?? stored;
  }

  Future<Uint8List?> _download(String url, File file) async {
    try {
      final response = await _dio.get<List<int>>(url);
      final bytes = Uint8List.fromList(response.data ?? const []);
      if (bytes.isEmpty) return null;
      await directory.create(recursive: true);
      // Written aside first: a cut in the middle must not leave half a tile.
      final part = File('${file.path}.part');
      await part.writeAsBytes(bytes);
      await part.rename(file.path);
      // Counted one after the other: parallel downloads share the folder.
      unawaited(_accounting = _accounting.then((_) => _account(bytes.length)));
      return bytes;
    } catch (_) {
      return null;
    }
  }

  File _fileFor(String url) => File(p.join(directory.path, sha1.convert(url.codeUnits).toString()));

  Future<void> _account(int added) async {
    try {
      final known = _size;
      _size =
          known == null ? (await _files()).fold<int>(0, (n, f) => n + f.$2.size) : known + added;
      if (_size! > maxBytes) await _trim();
    } on FileSystemException {
      _size = null; // Counted again with the next tile.
    }
  }

  Future<List<(File, FileStat)>> _files() async {
    final files = <(File, FileStat)>[];
    await for (final f in directory.list()) {
      if (f is! File || f.path.endsWith('.part')) continue;
      final stat = await f.stat();
      if (stat.type == FileSystemEntityType.file) files.add((f, stat));
    }
    return files;
  }

  /// Removes the oldest tiles until a tenth of the space is free again.
  Future<void> _trim() async {
    final files = await _files()
      ..sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
    var total = files.fold<int>(0, (n, f) => n + f.$2.size);
    for (final (file, stat) in files) {
      if (total <= maxBytes * 0.9) break;
      await file.delete();
      total -= stat.size;
    }
    _size = total;
  }

  /// Tiles covering a rectangle, from [fromZoom] to [toZoom].
  static List<(int, int, int)> cover({
    required double north,
    required double south,
    required double west,
    required double east,
    required int fromZoom,
    required int toZoom,
  }) {
    int column(double lng, int z) => ((lng + 180) / 360 * (1 << z)).floor().clamp(0, (1 << z) - 1);
    int row(double lat, int z) {
      final r = lat * pi / 180;
      return ((1 - log(tan(r) + 1 / cos(r)) / pi) / 2 * (1 << z)).floor().clamp(0, (1 << z) - 1);
    }

    return [
      for (var z = fromZoom; z <= toZoom; z++)
        for (var x = column(west, z); x <= column(east, z); x++)
          for (var y = row(north, z); y <= row(south, z); y++) (z, x, y),
    ];
  }

  /// Saves an area for offline use. Emits the share done, from 0 to 1, and
  /// finishes with an error when some tiles are missing.
  Stream<double> saveArea(List<(int, int, int)> tiles) async* {
    if (!offlineAllowed) throw StateError('This tile provider does not allow offline use.');
    var done = 0, failed = 0;
    const together = 4;
    for (var i = 0; i < tiles.length; i += together) {
      final batch = tiles.sublist(i, min(i + together, tiles.length));
      final results = await Future.wait([for (final (z, x, y) in batch) tile(z, x, y)]);
      done += batch.length;
      failed += results.where((r) => r == null).length;
      yield done / tiles.length;
    }
    if (failed > 0) throw TilesMissingException(failed);
  }
}

class TilesMissingException implements Exception {
  const TilesMissingException(this.count);
  final int count;
}
