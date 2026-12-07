import 'dart:math' as math;

import 'package:flutter/material.dart';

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
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _MapPainter(
                      buildings,
                      selected,
                      projection,
                      colors,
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
                    color: chosen ? colors.onPrimary : colors.onSurface,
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
    this.visibleCodes,
  );
  final List<CampusBuilding> buildings;
  final CampusBuilding selected;
  final _Projection projection;
  final ColorScheme colors;
  final Set<String> visibleCodes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPaint(Paint()..color = colors.surfaceContainer);
    final grid = Paint()..color = colors.outlineVariant.withValues(alpha: 0.4);
    for (var x = 20.0; x < size.width; x += 25) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 20.0; y < size.height; y += 25) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (final item in buildings) {
      final chosen = item.code == selected.code;
      final active = visibleCodes.contains(item.code);
      final points = item.footprint.map(projection.project).toList();
      final shape = Path()..addPolygon(points, true);
      canvas.drawPath(
        shape,
        Paint()
          ..color = chosen
              ? colors.primary
              : active
              ? colors.surface
              : colors.surfaceContainerHigh,
      );
      canvas.drawPath(
        shape,
        Paint()
          ..color = active ? colors.outline : colors.outlineVariant
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    for (final entrance in selected.entrances) {
      final center = projection.project(entrance.point);
      final fill = Paint()
        ..color = entrance.stepFree ? colors.tertiary : colors.outline;
      if (entrance.stepFree) {
        canvas.drawCircle(center, 7, Paint()..color = colors.surface);
        canvas.drawCircle(center, 5, fill);
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: center, width: 13, height: 13),
          Paint()..color = colors.surface,
        );
        canvas.drawRect(
          Rect.fromCenter(center: center, width: 9, height: 9),
          fill,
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
      oldDelegate.projection.size != projection.size;
}
