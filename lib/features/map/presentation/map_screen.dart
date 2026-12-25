import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../../missions/data/mission_store.dart';
import '../../missions/domain/mission.dart';
import '../../missions/presentation/mission_widgets.dart';
import '../../tracking/data/position_source.dart';
import '../data/tile_store.dart';

final tileStoreProvider = FutureProvider<TileStore>((ref) async {
  final cache = await getApplicationCacheDirectory();
  return TileStore(
      config: ref.watch(configProvider), directory: Directory(p.join(cache.path, 'tiles')));
});

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _map = MapController();
  final _pages = PageController(viewportFraction: 0.9);
  int _selected = 0;
  Fix? _me;
  bool _locating = false;
  double? _saving;

  @override
  void dispose() {
    _map.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _findMe() async {
    final l = context.l;
    setState(() => _locating = true);
    final source = ref.read(positionSourceProvider);
    if (await source.access() == LocationAccess.denied) await source.request();
    final fix = await source.current();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _me = fix ?? _me;
    });
    fix == null ? _say(l.mapNoMe) : _map.move(LatLng(fix.latitude, fix.longitude), 15);
  }

  Future<void> _saveArea(TileStore store) async {
    final l = context.l;
    final bounds = _map.camera.visibleBounds;
    final zoom = _map.camera.zoom.floor();
    final tiles = TileStore.cover(
      north: bounds.north,
      south: bounds.south,
      west: bounds.west,
      east: bounds.east,
      fromZoom: zoom,
      toZoom: (zoom + 3).clamp(zoom, 17),
    );
    if (tiles.length > TileStore.maxAreaTiles) return _say(l.mapTooLarge);
    setState(() => _saving = 0);
    try {
      await for (final share in store.saveArea(tiles)) {
        if (!mounted) return;
        setState(() => _saving = share);
      }
      _say(l.mapSaved);
    } catch (_) {
      if (mounted) _say(l.mapSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  void _select(int i, List<MissionItem> stops) {
    setState(() => _selected = i);
    final m = stops[i].mission;
    _map.move(LatLng(m.latitude!, m.longitude!), _map.camera.zoom);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final stops = [
      for (final i in ref.watch(missionsProvider).valueOrNull ?? const <MissionItem>[])
        if (i.mission.status.isOpen && i.mission.hasPosition) i,
    ];
    if (stops.isEmpty) {
      return Scaffold(
        body: MessageView(icon: MsIcons.map, title: l.mapNoPlaces, message: l.mapNoPlacesBody),
      );
    }
    final selected = _selected.clamp(0, stops.length - 1);
    final points = [for (final s in stops) LatLng(s.mission.latitude!, s.mission.longitude!)];
    final store = ref.watch(tileStoreProvider).valueOrNull;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCameraFit: points.length == 1
                        ? CameraFit.coordinates(coordinates: points, maxZoom: 14)
                        : CameraFit.coordinates(
                            coordinates: points, padding: const EdgeInsets.all(64)),
                    minZoom: 4,
                    maxZoom: 18,
                    backgroundColor: c.line,
                    interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
                  ),
                  children: [
                    if (store != null)
                      TileLayer(
                        urlTemplate: store.urlFor(0, 0, 0),
                        tileProvider: _StoredTiles(store),
                        maxNativeZoom: 18,
                        // The map stays bright in dark mode unless dimmed.
                        tileBuilder: dark
                            ? (_, tile, __) => ColorFiltered(
                                  colorFilter:
                                      const ColorFilter.mode(Color(0x66000000), BlendMode.darken),
                                  child: tile,
                                )
                            : null,
                      ),
                    if (_me != null)
                      CircleLayer(circles: [
                        CircleMarker(
                          point: LatLng(_me!.latitude, _me!.longitude),
                          radius: _me!.accuracy,
                          useRadiusInMeter: true,
                          color: c.main.withValues(alpha: 0.18),
                        ),
                      ]),
                    MarkerLayer(
                      rotate: true,
                      markers: [
                        if (_me != null)
                          Marker(
                            point: LatLng(_me!.latitude, _me!.longitude),
                            width: 26,
                            height: 26,
                            child: Semantics(
                              label: l.mapMe,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: c.main,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 4),
                                ),
                              ),
                            ),
                          ),
                        for (final (i, s) in stops.indexed)
                          if (i != selected) _marker(i, s.mission, stops, false),
                        _marker(selected, stops[selected].mission, stops, true),
                      ],
                    ),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: ColoredBox(
                    color: c.surface,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      child: Text(store?.attribution ?? '',
                          textDirection: TextDirection.ltr,
                          style: context.text.bodySmall!.copyWith(fontSize: 12, color: c.ink)),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 14,
                  top: 14,
                  child: Column(
                    children: [
                      _MapButton(
                        icon: MsIcons.position,
                        label: l.mapMe,
                        busy: _locating,
                        onPressed: _findMe,
                      ),
                      if (store != null && store.offlineAllowed) ...[
                        const SizedBox(height: 12),
                        _MapButton(
                          icon: MsIcons.download,
                          label: _saving == null
                              ? l.mapSave
                              : l.mapSaving('${(_saving! * 100).round()}'),
                          busy: _saving != null,
                          value: _saving,
                          onPressed: () => _saveArea(store),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: c.ground,
            child: SizedBox(
              height: 196 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.7),
              child: PageView.builder(
                controller: _pages,
                onPageChanged: (i) => _select(i, stops),
                itemCount: stops.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.fromLTRB(6, 12, 6, 12),
                  child: SingleChildScrollView(child: MissionRowTile(stops[i])),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Marker _marker(int i, Mission m, List<MissionItem> stops, bool selected) {
    final c = context.ms;
    final width = selected ? 62.0 : 50.0;
    final urgent = m.priority == MissionPriority.urgent;
    final color = selected ? c.accent : (urgent ? c.danger : c.main);
    final on = selected ? c.onAccent : (urgent ? c.onDanger : c.onMain);
    return Marker(
      point: LatLng(m.latitude!, m.longitude!),
      width: width,
      height: width * 1.22,
      // The tip of the label is on the spot.
      alignment: Alignment.topCenter,
      child: Semantics(
        button: true,
        label: '${i + 1}, ${context.tr(m.place)}',
        child: GestureDetector(
          onTap: () {
            _select(i, stops);
            _pages.animateToPage(i,
                duration: context.calm
                    ? const Duration(milliseconds: 1)
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic);
          },
          child: CustomPaint(
            painter: _StopPainter(color, c.surface, c.ink),
            child: Padding(
              padding: EdgeInsets.only(bottom: width * 0.3),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${i + 1}',
                        style: codeStyle(selected ? 25 : 20, color: on),
                        textScaler: TextScaler.noScaling),
                    if (urgent) Icon(MsIcons.priorityUrgent, size: width * 0.36, color: on),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A label whose lower edge points at the place.
class _StopPainter extends CustomPainter {
  const _StopPainter(this.color, this.edge, this.line);

  final Color color;
  final Color edge;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    Path shape(double inset) {
      final w = size.width, h = size.height, cut = w * 0.2;
      return Path()
        ..addPolygon([
          Offset(cut + inset * 0.4, inset),
          Offset(w - cut - inset * 0.4, inset),
          Offset(w - inset, cut + inset * 0.4),
          Offset(w - inset, h - w / 2 - inset * 0.4),
          Offset(w / 2, h - inset * 1.4),
          Offset(inset, h - w / 2 - inset * 0.4),
          Offset(inset, cut + inset * 0.4),
        ], true);
    }

    // Dark line, light line, colour: visible on any map.
    canvas
      ..drawPath(shape(0), Paint()..color = line)
      ..drawPath(shape(2), Paint()..color = edge)
      ..drawPath(shape(5), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StopPainter old) =>
      old.color != color || old.edge != edge || old.line != line;
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.value,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool busy;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    return IconButton(
      tooltip: label,
      style: IconButton.styleFrom(
        backgroundColor: c.surface,
        disabledBackgroundColor: c.surface,
        fixedSize: const Size(64, 64),
        shape: LuggageLabelBorder(cut: 14, hole: 0, side: BorderSide(color: c.ink, width: 2)),
      ),
      onPressed: busy ? null : onPressed,
      icon: busy
          ? SizedBox.square(
              dimension: 26, child: CircularProgressIndicator(strokeWidth: 4, value: value))
          : Icon(icon, size: 32, color: c.ink),
    );
  }
}

/// Feeds the map from the [TileStore]. A missing tile is left blank: markers
/// and distances stay usable without a background.
class _StoredTiles extends TileProvider {
  _StoredTiles(this.store);

  final TileStore store;

  @override
  ImageProvider getImage(TileCoordinates at, TileLayer options) =>
      _TileImage(store, at.z, at.x, at.y);
}

class _TileImage extends ImageProvider<_TileImage> {
  const _TileImage(this.store, this.z, this.x, this.y);

  final TileStore store;
  final int z, x, y;

  @override
  Future<_TileImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_TileImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_load(key));

  Future<ImageInfo> _load(_TileImage key) async {
    final bytes = await store.tile(z, x, y);
    if (bytes == null) {
      // Not kept in memory, so the tile is asked again when the network is back.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
      return ImageInfo(image: await _blank());
    }
    final codec = await ui.instantiateImageCodec(bytes);
    return ImageInfo(image: (await codec.getNextFrame()).image);
  }

  static Future<ui.Image> _blank() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder);
    final picture = recorder.endRecording();
    final image = await picture.toImage(1, 1);
    picture.dispose();
    return image;
  }

  @override
  bool operator ==(Object other) =>
      other is _TileImage && other.store == store && other.z == z && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(store, z, x, y);
}
