/// Вариант поля: английское (33), европейское (37, добавлены 4 угла)
/// или треугольное (15 треугольных ячеек, ходы включают диагональ).
enum BoardVariant { english, european, triangle }

extension BoardVariantInfo on BoardVariant {
  /// Число игровых ячеек поля.
  int get cells => switch (this) {
        BoardVariant.english => 33,
        BoardVariant.european => 37,
        BoardVariant.triangle => 15,
      };
}

/// Геометрия поля «Тактики» (англ. Peg Solitaire / English board).
///
/// Поле — крест из 33 ячеек (европейское — 37), вписанный в сетку 7×7.
/// Индексация плоская: `index = row * size + col`, всего 49 позиций.
class BoardGeometry {
  BoardGeometry._();

  /// Активный вариант поля.
  static BoardVariant variant = BoardVariant.english;

  static List<int> _playable = _buildPlayable();

  /// Переключает вариант и пересобирает список игровых ячеек.
  static void useVariant(BoardVariant value) {
    if (variant == value) {
      return;
    }
    variant = value;
    _playable = _buildPlayable();
  }

  /// Сторона сетки (7×7).
  static const int size = 7;

  /// Число позиций в массиве поля (включая неигровые углы).
  static const int cellCount = size * size;

  /// Число игровых ячеек креста.
  static int get playableCells => _playable.length;

  /// Центр креста — (3, 3) с нуля, то есть (4, 4) в нумерации с единицы.
  static const int centerIndex = 3 * size + 3;

  static bool get isTriangle => variant == BoardVariant.triangle;

  /// Рядов в треугольном поле.
  static const int triangleRows = 5;

  /// Клетка, пустая в стартовой позиции и «центр» для идеальной победы.
  /// У треугольного поля — (2, 1).
  static int get startEmptyIndex => isTriangle ? 2 * size + 1 : centerIndex;

  static const List<int> _dRowCross = <int>[-1, 0, 1, 0];
  static const List<int> _dColCross = <int>[0, -1, 0, 1];
  static const List<int> _dRowTri = <int>[-1, 0, 1, 0, 1, -1];
  static const List<int> _dColTri = <int>[0, -1, 0, 1, 1, -1];

  /// Направления ходов: у крестов вертикаль и горизонталь, у треугольника
  /// ещё диагональ (ряд+1, столбец+1) и обратная к ней.
  static List<int> get dRow => isTriangle ? _dRowTri : _dRowCross;
  static List<int> get dCol => isTriangle ? _dColTri : _dColCross;

  /// Игровые ячейки креста (отсортированы по возрастанию индекса).
  static List<int> get playableIndexes => _playable;

  static List<int> _buildPlayable() {
    final List<int> result = <int>[];
    for (int i = 0; i < cellCount; i++) {
      if (isPlayableIndex(i)) {
        result.add(i);
      }
    }
    return List<int>.unmodifiable(result);
  }

  static bool inBounds(int row, int col) =>
      row >= 0 && row < size && col >= 0 && col < size;

  /// Угловые квадраты 2×2 — неигровая зона.
  static bool isCorner(int row, int col) {
    if (!((row < 2 || row >= size - 2) && (col < 2 || col >= size - 2))) {
      return false;
    }
    if (variant == BoardVariant.european) {
      // Европейское поле: в каждом углу играбельна клетка, ближайшая к центру.
      final bool innerRow = row == 1 || row == size - 2;
      final bool innerCol = col == 1 || col == size - 2;
      return !(innerRow && innerCol);
    }
    return true;
  }

  static bool isPlayable(int row, int col) {
    if (!inBounds(row, col)) {
      return false;
    }
    if (isTriangle) {
      return row < triangleRows && col <= row;
    }
    return !isCorner(row, col);
  }

  static bool isPlayableIndex(int index) =>
      index >= 0 && index < cellCount && isPlayable(rowOf(index), colOf(index));

  static int index(int row, int col) => row * size + col;

  static int rowOf(int index) => index ~/ size;

  static int colOf(int index) => index % size;
}
