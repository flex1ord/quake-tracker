import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../domain/entities/quake_earthquake.dart';
import '../../domain/services/felt_zone.dart';

/// Карта мира с эпицентрами и оценочными зонами ощутимости.
///
/// Сетевые тайлы подключаются только при [showBaseMap] — виджет-тесты и
/// превью собирают карту без единого запроса наружу. Радиус зон считается
/// готовым доменным сервисом [FeltZone], здесь только отрисовка.
class QuakeMapView extends StatelessWidget {
  /// Собирает карту из готового списка событий.
  const QuakeMapView({
    required this.quakes,
    required this.onQuakeTap,
    this.showBaseMap = true,
    this.initialZoom = 2.4,
    this.interactive = true,
    this.center,
    super.key,
  });

  /// События, которые показываем на карте.
  final List<QuakeEarthquake> quakes;

  /// Тап по эпицентру — обычно навигация на деталку.
  final ValueChanged<QuakeEarthquake> onQuakeTap;

  /// false — без сетевых тайлов (нужно виджет-тестам и превью).
  final bool showBaseMap;

  /// Стартовый масштаб карты.
  final double initialZoom;

  /// false — карта статичная, жесты отключены (превью на карточке).
  final bool interactive;

  /// Стартовый центр. По умолчанию — мир целиком; для превью в деталке
  /// передаём координаты конкретного события.
  final LatLng? center;

  /// Отступ легенды снизу, когда под ней стоит плашка атрибуции OSM.
  static const double _legendBottomWithAttribution = 44;

  /// Отступ легенды снизу, когда атрибуции нет.
  static const double _legendBottom = 12;

  @override
  Widget build(BuildContext context) {
    if (quakes.isEmpty) {
      return const AppEmptyView(
        message: 'Пока нечего показывать на карте',
        hint: 'Обновите ленту или выберите другой период',
      );
    }

    final hasFeltZones = quakes.any(
      (quake) =>
          FeltZone.radiusKm(
            magnitude: quake.magnitude,
            depthKm: quake.depthKm,
          ) >
          0,
    );

    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            // Мир в Меркаторе квадратный, поэтому на широком окне при низком
            // зуме он повторяется по горизонтали — и эпицентры «размножаются».
            // Поднимаем нижнюю границу зума до той, при которой 360° ещё
            // шире окна: так копий мира на экране не бывает.
            final minZoomByWidth = constraints.maxWidth > 256
                ? math.log(constraints.maxWidth / 256) / math.ln2
                : 1.0;
            final minZoom = math.max(1.5, minZoomByWidth);

            // На экране карты показываем мир целиком: события разбросаны по
            // планете, и любой автокадр по подмножеству прятал бы часть из них.
            // В деталке центр задан явно — там фокус на одном событии.
            final fitted = center == null
                ? _worldFrame(constraints.biggest, minZoom)
                : null;

            return FlutterMap(
              options: MapOptions(
                initialCenter: fitted?.center ?? center ?? const LatLng(10, 0),
                initialZoom: fitted?.zoom ?? initialZoom,
                minZoom: minZoom,
                maxZoom: 12,
                // Поля вокруг карты (там, где квадрат Меркатора не достаёт
                // до края экрана) красим в цвет океана, а не в цвет темы:
                // так они читаются как продолжение моря, а не как дырка.
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF12313D)
                    : const Color(0xFFAAD3DF),
                // Служебная сетка flutter_map на полях выглядела как розовая
                // клетка — она тут не нужна.
                backgroundGridOptions: null,
                // Центр не уводим за пределы мира, а по широте ещё и не
                // даём уехать в пустоту за полюсами.
                cameraConstraint: const CameraConstraint.containLatitude(
                  -85,
                  85,
                ),
                interactionOptions: interactive
                    ? const InteractionOptions(flags: InteractiveFlag.all)
                    : const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                if (showBaseMap)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.flex1ord.quake_tracker',
                    // Явный сетевой провайдер без дискового кеша. Встроенный
                    // кеш тайлов лезет в каталог приложения и падает там, где
                    // тот недоступен на запись (лок-даун-политики, песочницы) —
                    // карта при этом остаётся пустой. Тайлы мелкие, не критично.
                    tileProvider: NetworkTileProvider(
                      cachingProvider: const DisabledMapCachingProvider(),
                    ),
                  ),
                _FeltZoneLayer(quakes: quakes),
                _EpicenterLayer(quakes: quakes, onQuakeTap: onQuakeTap),
                if (showBaseMap) const _OsmAttribution(),
              ],
            );
          },
        ),
        // Легенда нужна только когда на карте есть хоть одна зона: иначе она
        // объясняет то, чего не видно.
        if (hasFeltZones)
          _MapLegend(
            bottomInset: showBaseMap
                ? _legendBottomWithAttribution
                : _legendBottom,
          ),
      ],
    );
  }
}

/// Кадр «весь мир»: центр в нулевом меридиане, зум — максимальный, при
/// котором Меркатор целиком влезает в экран.
///
/// Но не ниже [minZoom]: если мир влезает по высоте только за счёт того, что
/// он уже экрана, карта начнёт повторяться по горизонтали и эпицентры
/// «размножатся». Поэтому жертвуем вертикальными полями, а не уникальностью.
({LatLng center, double zoom}) _worldFrame(Size size, double minZoom) {
  if (size.width <= 0 || size.height <= 0) {
    return (center: const LatLng(10, 0), zoom: math.max(2.4, minZoom));
  }

  // Квадрат Меркатора в пикселях на зуме z — 256 * 2^z.
  final zoomByWidth = math.log(size.width / _tileSize) / math.ln2;
  final zoomByHeight = math.log(size.height / _tileSize) / math.ln2;
  final fitZoom = math.min(zoomByWidth, zoomByHeight);

  return (
    center: const LatLng(10, 0),
    zoom: math.max(fitZoom, minZoom).clamp(1.0, 5.0).toDouble(),
  );
}

/// Сторона одной тайловой плитки в пикселях — базовая константа веб-карт.
const double _tileSize = 256;

/// Полупрозрачные круги оценочной зоны ощутимости вокруг эпицентров.
///
/// Радиус в метрах, поэтому зона растёт и уменьшается вместе с зумом карты.
class _FeltZoneLayer extends StatelessWidget {
  const _FeltZoneLayer({required this.quakes});

  /// События, для которых пробуем нарисовать зону.
  final List<QuakeEarthquake> quakes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final circles = <CircleMarker<Object>>[];

    for (final quake in quakes) {
      final radiusKm = FeltZone.radiusKm(
        magnitude: quake.magnitude,
        depthKm: quake.depthKm,
      );
      // Событие слабее порога ощутимости — зоны у него нет.
      if (radiusKm <= 0) continue;

      final color = quake.magnitudeColor(scheme);
      circles.add(
        CircleMarker<Object>(
          point: LatLng(quake.latitude, quake.longitude),
          radius: radiusKm * 1000,
          useRadiusInMeter: true,
          color: color.withValues(alpha: 0.15),
          borderColor: color.withValues(alpha: 0.55),
          borderStrokeWidth: 1,
        ),
      );
    }

    if (circles.isEmpty) return const SizedBox.shrink();

    return CircleLayer<Object>(circles: circles);
  }
}

/// Кружки эпицентров, по тапу открывающие событие.
class _EpicenterLayer extends StatelessWidget {
  const _EpicenterLayer({required this.quakes, required this.onQuakeTap});

  /// События, которые превращаем в маркеры.
  final List<QuakeEarthquake> quakes;

  /// Колбэк тапа по конкретному маркеру.
  final ValueChanged<QuakeEarthquake> onQuakeTap;

  /// Сторона маркера в логических пикселях.
  static const double _markerSize = 26;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return MarkerLayer(
      markers: [
        for (final quake in quakes)
          Marker(
            point: LatLng(quake.latitude, quake.longitude),
            width: _markerSize,
            height: _markerSize,
            child: GestureDetector(
              key: Key('quake-marker-${quake.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onQuakeTap(quake),
              child: Semantics(
                label: _epicenterLabel(quake),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: quake.magnitudeColor(scheme),
                    // Светлая обводка отделяет эпицентр от тайлов карты.
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Подпись эпицентра для скринридера: «Эпицентр M4.5, 12 km NE of ...».
  String _epicenterLabel(QuakeEarthquake quake) {
    final magnitude = quake.magnitude;
    final magnitudeLabel = magnitude == null
        ? 'M?'
        : 'M${magnitude.toStringAsFixed(1)}';
    return 'Эпицентр $magnitudeLabel, ${quake.place}';
  }
}

/// Плашка атрибуции OpenStreetMap: тайлы требуют указания источника.
///
/// `SimpleAttributionLayer` — актуальный (v2) способ, без deprecated-виджетов:
/// текст виден сразу, без нажатия на иконку.
class _OsmAttribution extends StatelessWidget {
  const _OsmAttribution();

  @override
  Widget build(BuildContext context) {
    return SimpleAttributionLayer.singleLink(
      text: '© OpenStreetMap contributors',
    );
  }
}

/// Легенда карты: маленькая плашка над атрибуцией OSM.
class _MapLegend extends StatelessWidget {
  const _MapLegend({required this.bottomInset});

  /// Отступ от нижнего края карты, чтобы не наехать на атрибуцию.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Positioned(
      left: 12,
      right: 12,
      bottom: bottomInset,
      child: Align(
        alignment: Alignment.bottomRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: scheme.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.error.withValues(alpha: 0.15),
                      border: Border.all(
                        color: scheme.error.withValues(alpha: 0.55),
                      ),
                    ),
                    child: const SizedBox(width: 12, height: 12),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Зона — оценка по магнитуде',
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
