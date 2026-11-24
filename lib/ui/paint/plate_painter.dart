import 'package:flutter/widgets.dart';

import '../../domain/board_geometry.dart';
import '../board/board_metrics.dart';
import '../theme.dart';

/// Статичные плитки-клетки креста. Перерисовывается только при смене
/// размера, поэтому лежит под `RepaintBoundary`.
@immutable
final class BoardPlatePainter extends CustomPainter {
  const BoardPlatePainter(this.metrics);

  final BoardMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    if (BoardGeometry.isTriangle) {
      _paintTriangle(canvas);
      return;
    }
    final double cell = metrics.cellSize;
    final double radius = cell * 0.24;
    final Rect cross = Rect.fromLTWH(
      metrics.pad * 0.4,
      metrics.pad * 0.4,
      metrics.side - metrics.pad * 0.8,
      metrics.side - metrics.pad * 0.8,
    );

    // Каждая игровая клетка — скруглённая плитка шага `cell + gap`; в углах между
    // плитками остаются тёмные ромбики-швы.
    final List<RRect> tiles = <RRect>[
      for (final int index in BoardGeometry.playableIndexes)
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: metrics.centerOf(index),
            width: cell + metrics.gap,
            height: cell + metrics.gap,
          ),
          Radius.circular(radius),
        ),
    ];
    final Path path = Path();
    for (final RRect tile in tiles) {
      path.addRRect(tile);
    }

    // Тень креста.
    canvas.drawShadow(path, const Color(0x66000000), metrics.side * 0.02, false);

    // Пластик: синий градиент и блик.
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      cross,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppPalette.plateTop, AppPalette.plateBottom],
        ).createShader(cross),
    );
    canvas.drawRect(
      cross,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0x22FFFFFF), Color(0x00FFFFFF), Color(0x2A000000)],
          stops: <double>[0, 0.45, 1],
        ).createShader(cross),
    );
    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = metrics.side * 0.006
        ..color = AppPalette.plateEdge,
    );

    // Гнёзда: утопленные тёмные круги с тонким светлым ободком.
    final double socketRadius = metrics.cellSize * 0.26;
    final Paint socket = Paint()..color = AppPalette.socket;
    final Paint rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = metrics.cellSize * 0.03
      ..color = AppPalette.socketRim;
    for (final int index in BoardGeometry.playableIndexes) {
      final Offset c = metrics.centerOf(index);
      canvas.drawCircle(c, socketRadius, socket);
      canvas.drawCircle(c, socketRadius, rim);
    }
  }

  /// Треугольное поле: мозаика из треугольных плиток. Вершиной вверх —
  /// ячейки с гнёздами, вершиной вниз — промежутки между ними.
  void _paintTriangle(Canvas canvas) {
    final double w = metrics.triWidth;
    final double h = metrics.triHeight;
    const double shrink = 0.94;

    Path tri(Offset a, Offset b, Offset c) {
      final Offset mid = Offset((a.dx + b.dx + c.dx) / 3, (a.dy + b.dy + c.dy) / 3);
      Offset s(Offset p) => mid + (p - mid) * shrink;
      return Path()
        ..moveTo(s(a).dx, s(a).dy)
        ..lineTo(s(b).dx, s(b).dy)
        ..lineTo(s(c).dx, s(c).dy)
        ..close();
    }

    final Path ups = Path();
    final Path downs = Path();
    for (int row = 0; row < BoardGeometry.triangleRows; row++) {
      for (int col = 0; col <= row; col++) {
        final Offset apex = metrics.triApex(row, col);
        ups.addPath(
          tri(apex, Offset(apex.dx - w / 2, apex.dy + h), Offset(apex.dx + w / 2, apex.dy + h)),
          Offset.zero,
        );
        if (col < row) {
          downs.addPath(
            tri(apex, Offset(apex.dx + w, apex.dy), Offset(apex.dx + w / 2, apex.dy + h)),
            Offset.zero,
          );
        }
      }
    }
    final Path all = Path()
      ..addPath(ups, Offset.zero)
      ..addPath(downs, Offset.zero);
    final Rect bounds = all.getBounds();

    canvas.drawShadow(all, const Color(0x66000000), metrics.side * 0.02, false);
    canvas.save();
    canvas.clipPath(all);
    final Paint fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[AppPalette.plateTop, AppPalette.plateBottom],
      ).createShader(bounds);
    canvas.drawRect(bounds, fill);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0x22FFFFFF), Color(0x00FFFFFF), Color(0x2A000000)],
          stops: <double>[0, 0.45, 1],
        ).createShader(bounds),
    );
    canvas.restore();
    // Промежуточные треугольники темнее, чтобы ячейки читались.
    canvas.drawPath(downs, Paint()..color = const Color(0x55000000));
    canvas.drawPath(
      all,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = metrics.side * 0.006
        ..color = AppPalette.plateEdge,
    );
    _paintSockets(canvas);
  }

  void _paintSockets(Canvas canvas) {
    final double socketRadius = metrics.cellSize * 0.26;
    final Paint socket = Paint()..color = AppPalette.socket;
    final Paint rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = metrics.cellSize * 0.03
      ..color = AppPalette.socketRim;
    for (final int index in BoardGeometry.playableIndexes) {
      final Offset c = metrics.centerOf(index);
      canvas.drawCircle(c, socketRadius, socket);
      canvas.drawCircle(c, socketRadius, rim);
    }
  }

  @override
  bool shouldRepaint(BoardPlatePainter oldDelegate) =>
      oldDelegate.metrics != metrics;
}
