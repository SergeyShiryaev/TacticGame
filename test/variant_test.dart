import 'package:flutter_test/flutter_test.dart';
import 'package:tactics/domain/board.dart';
import 'package:tactics/domain/board_geometry.dart';
import 'package:tactics/domain/solver.dart';

int cell(int row, int col) => row * 7 + col;

void main() {
  setUp(() => BoardGeometry.useVariant(BoardVariant.european));
  tearDown(() => BoardGeometry.useVariant(BoardVariant.english));

  group('Европейское поле', () {
    test('37 игровых клеток, добавлены 4 угла', () {
      expect(BoardGeometry.playableCells, 37);
      for (final int index in <int>[cell(1, 1), cell(1, 5), cell(5, 1), cell(5, 5)]) {
        expect(BoardGeometry.isPlayableIndex(index), isTrue);
      }
      expect(BoardGeometry.isPlayableIndex(cell(0, 0)), isFalse);
      expect(BoardGeometry.isPlayableIndex(cell(0, 1)), isFalse);
    });

    test('старт: 36 фишек и 4 первых хода', () {
      final Board b = Board.initial();
      expect(b.pegCount, 36);
      int total = 0;
      for (final int index in BoardGeometry.playableIndexes) {
        total += b.movesFrom(index).length;
      }
      expect(total, 4);
    });

    test('подсказка работает', () {
      final HintResult r = PegSolver(budget: 1000).hint(Board.initial());
      expect(r.move, isNotNull);
    });

    test('английское поле не изменилось', () {
      BoardGeometry.useVariant(BoardVariant.english);
      expect(BoardGeometry.playableCells, 33);
      expect(Board.initial().pegCount, 32);
    });
  });

  group('Треугольное поле', () {
    setUp(() => BoardGeometry.useVariant(BoardVariant.triangle));

    test('15 клеток, 14 фишек на старте, пуста (2,1)', () {
      expect(BoardGeometry.playableCells, 15);
      final Board b = Board.initial();
      expect(b.pegCount, 14);
      expect(b.isEmptyAt(cell(2, 1)), isTrue);
      expect(BoardGeometry.isPlayableIndex(cell(0, 1)), isFalse);
    });

    test('первые ходы: два, один из них диагональный', () {
      final Board b = Board.initial();
      int total = 0;
      for (final int index in BoardGeometry.playableIndexes) {
        total += b.movesFrom(index).length;
      }
      expect(total, 2);
      expect(b.jumpTo(cell(4, 3), cell(2, 1)), isNotNull);
      expect(b.jumpTo(cell(4, 1), cell(2, 1)), isNotNull);
    });

    test('диагональ в сторону (+1,-1) запрещена', () {
      final Board b = Board.fromOccupied(<int>[cell(2, 2), cell(3, 1)]);
      expect(b.jumpTo(cell(2, 2), cell(4, 0)), isNull);
      final Board d = Board.fromOccupied(<int>[cell(2, 0), cell(3, 1)]);
      expect(d.jumpTo(cell(2, 0), cell(4, 2)), isNotNull);
    });

    test('подсказка работает', () {
      final HintResult r = PegSolver(budget: 100000).hint(Board.initial());
      expect(r.move, isNotNull);
    });
  });
}
