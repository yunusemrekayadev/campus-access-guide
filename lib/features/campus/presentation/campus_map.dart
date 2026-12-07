import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../domain/campus.dart';
import 'campus_widgets.dart';

class CampusMap extends StatelessWidget {
  const CampusMap({
    required this.buildings,
    required this.visibleCodes,
    required this.selected,
    required this.onSelected,
    super.key,
  });
  final List<CampusBuilding> buildings;
  final Set<String> visibleCodes;
  final CampusBuilding selected;
  final ValueChanged<CampusBuilding> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = CampusPalette.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.strings.mapDescription,
      child: SizedBox(
        height: 310,
        child: LayoutBuilder(
          builder: (context, limits) {
            final size = limits.biggest;
            final coordinates = [
              for (final building in buildings) ...[
                ...building.footprint,
                ...building.entrances.map((entry) => entry.point),
              ],
            ];
            final projection = _Projection(coordinates, size);
            return ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _MapPainter(
                      buildings,
                      selected,
                      projection,
                      colors,
                      palette,
                      visibleCodes,
                    ),
                  ),
                  for (final building in buildings)
                    if (visibleCodes.contains(building.code))
                      _marker(context, building, projection),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _marker(
    BuildContext context,
    CampusBuilding building,
    _Projection projection,
  ) {
    final points = building.footprint
        .take(building.footprint.length - 1)
        .map(projection.project);
    final center =
        points.reduce((a, b) => a + b) /
        (building.footprint.length - 1).toDouble();
    final chosen = selected.code == building.code;
    final colors = Theme.of(context).colorScheme;
    final palette = CampusPalette.of(context);
    final label = building.name(context.language);
    return Positioned(
      left: center.dx - 30,
      top: center.dy - 24,
      width: 60,
      height: 48,
      child: Semantics(
        label: label,
        selected: chosen,
        button: true,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: InkWell(
            onTap: () => onSelected(building),
            borderRadius: BorderRadius.circular(12),
            child: Center(
              child: ExcludeSemantics(
                child: Text(
                  building.abbreviation,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: chosen ? palette.onHero : colors.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Projection {
  _Projection(List<CampusPoint> points, this.size) {
    final x = points.map((point) => point.longitude);
    final y = points.map((point) => point.latitude);
    final left = x.reduce(math.min);
    final right = x.reduce(math.max);
    final bottom = y.reduce(math.min);
    final top = y.reduce(math.max);
    _longitude = (left + right) / 2;
    _latitude = (bottom + top) / 2;
    _ratio = math.max(0.01, math.cos(_latitude * math.pi / 180));
    _scale = math.min(
      math.max(1, size.width - 86) /
          math.max(0.000001, (right - left) * _ratio),
      math.max(1, size.height - 70) / math.max(0.000001, top - bottom),
    );
  }
  final Size size;
  late final double _longitude;
  late final double _latitude;
  late final double _ratio;
  late final double _scale;

  Offset project(CampusPoint point) => Offset(
    size.width / 2 + (point.longitude - _longitude) * _ratio * _scale,
    size.height / 2 - (point.latitude - _latitude) * _scale,
  );
}

class _MapPainter extends CustomPainter {
  _MapPainter(
    this.buildings,
    this.selected,
    this.projection,
    this.colors,
    this.palette,
    this.visibleCodes,
  );
  final List<CampusBuilding> buildings;
  final CampusBuilding selected;
  final _Projection projection;
  final ColorScheme colors;
  final CampusPalette palette;
  final Set<String> visibleCodes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPaint(Paint()..color = palette.mapGround);
    final dot = Paint()..color = palette.mapGrid;
    for (var x = 12.0; x < size.width; x += 22) {
      for (var y = 12.0; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 1.4, dot);
      }
    }
    final shapes = [
      for (final item in buildings)
        (
          item,
          Path()
            ..addPolygon(item.footprint.map(projection.project).toList(), true),
        ),
    ];
    for (final (item, shape) in shapes) {
      final chosen = item.code == selected.code;
      final active = visibleCodes.contains(item.code);
      final bounds = shape.getBounds();
      canvas.drawShadow(
        shape,
        chosen ? colors.primary : Colors.black,
        chosen ? 8 : (active ? 3 : 0),
        false,
      );
      final fill = Paint();
      if (chosen) {
        fill.shader = palette.heroGradient.createShader(bounds);
      } else {
        fill.color = active
            ? palette.mapBuilding
            : palette.mapBuilding.withValues(alpha: 0.45);
      }
      canvas.drawPath(shape, fill);
      canvas.drawPath(
        shape,
        Paint()
          ..color = chosen
              ? colors.primary
              : active
              ? colors.outline
              : colors.outlineVariant
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = chosen ? 2 : 1.2,
      );
    }
    for (final entrance in selected.entrances) {
      final center = projection.project(entrance.point);
      final ring = Paint()..color = palette.mapBuilding;
      if (entrance.stepFree) {
        canvas.drawCircle(center, 9, ring);
        canvas.drawCircle(center, 6.5, Paint()..color = palette.stepFree);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: 17, height: 17),
            const Radius.circular(5),
          ),
          ring,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: 12, height: 12),
            const Radius.circular(3),
          ),
          Paint()..color = palette.stepped,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.buildings != buildings ||
      oldDelegate.selected != selected ||
      oldDelegate.visibleCodes != visibleCodes ||
      oldDelegate.colors != colors ||
      oldDelegate.palette != palette ||
      oldDelegate.projection.size != projection.size;
}
