import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart';

import '../../domain/board_geometry.dart';

/// Метрика поля в локальных координатах квадрата board. Всё считается из
/// короткой стороны доступной области, поэтому крест влезает и на iPhone SE,
/// и на вытянутом Android-экране, и в ландшафте.
@immutable
final class BoardMetrics {
  BoardMetrics(this.size)
      : side = _minSide(size),
        pad = _minSide(size) * 0.055,
        gap = _minSide(size) * 0.038;

  /// Иное значение с той же длиной стороны равно прежнему (== сравнивает
  /// размер) — слою фишек это даёт признак «метрики не менялись».
  bool sameSize(Size other) => size.width == other.width && size.height == other.height;

  static double _minSide(Size s) => (s.width < s.height ? s.width : s.height);

  final Size size;

  /// Сторона квадрата, в который вписан крест.
  final double side;
  final double pad;
  final double gap;

  double get cellSize => BoardGeometry.isTriangle
      ? triWidth * 0.7
      : (side - 2 * pad - (BoardGeometry.size - 1) * gap) / BoardGeometry.size;

  /// Треугольное поле: ширина основания одной треугольной ячейки.
  double get triWidth => (side - 2 * pad) / BoardGeometry.triangleRows;

  /// Высота равностороннего треугольника.
  double get triHeight => triWidth * 0.8660254037844386;

  /// Верх треугольного поля (поле центрируется по вертикали).
  double get triTop => (side - BoardGeometry.triangleRows * triHeight) / 2;

  /// Центр верхней (вершиной вверх) треугольной ячейки — точка вершины и y верха.
  Offset triApex(int row, int col) => Offset(
        pad + (col + (BoardGeometry.triangleRows - 1 - row) / 2 + 0.5) * triWidth,
        triTop + row * triHeight,
      );

  double get pegDiameter => cellSize * 0.84;

  double _step(double cellSize) => cellSize + gap;

  Offset centerOf(int index) {
    final int row = BoardGeometry.rowOf(index);
    final int col = BoardGeometry.colOf(index);
    if (BoardGeometry.isTriangle) {
      final Offset apex = triApex(row, col);
      return Offset(apex.dx, apex.dy + triHeight * 2 / 3);
    }
    final double c = cellSize;
    final double step = _step(c);
    return Offset(pad + col * step + c / 2, pad + row * step + c / 2);
  }

  Offset topLeftOf(int index, double objectSize) {
    final Offset c = centerOf(index);
    return Offset(c.dx - objectSize / 2, c.dy - objectSize / 2);
  }

  /// Ближайшая игровая клетка под точкой (для drag-and-drop), либо null.
  int? cellAt(Offset local) {
    if (BoardGeometry.isTriangle) {
      int? best;
      double bestDist = triWidth * 0.5;
      for (final int index in BoardGeometry.playableIndexes) {
        final double dist = (local - centerOf(index)).distance;
        if (dist < bestDist) {
          bestDist = dist;
          best = index;
        }
      }
      return best;
    }
    final double c = cellSize;
    final double step = _step(c);
    if (local.dx < 0 || local.dy < 0 || local.dx > size.width || local.dy > size.height) {
      return null;
    }
    final int col = ((local.dx - pad - c / 2) / step).round();
    final int row = ((local.dy - pad - c / 2) / step).round();
    if (!BoardGeometry.inBounds(row, col)) {
      return null;
    }
    final int index = BoardGeometry.index(row, col);
    if (!BoardGeometry.isPlayableIndex(index)) {
      return null;
    }
    final Offset center = centerOf(index);
    final double limit = c * 0.62;
    if ((local.dx - center.dx).abs() > limit || (local.dy - center.dy).abs() > limit) {
      return null;
    }
    return index;
  }

  @override
  bool operator ==(Object other) =>
      other is BoardMetrics &&
      other.size.width == size.width &&
      other.size.height == size.height;

  @override
  int get hashCode => Object.hash(size.width, size.height);
}
