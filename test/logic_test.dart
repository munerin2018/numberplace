// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:numberplace/game/logic.dart';

void main() {
  group('配置判定', () {
    test('同じ行に同じ数字は置けない', () {
      final g = List.generate(9, (_) => List.filled(9, 0));
      g[0][0] = 5;
      expect(canPlace(g, 0, 3, 5), isFalse);
      expect(canPlace(g, 0, 3, 6), isTrue);
    });
    test('同じ列に同じ数字は置けない', () {
      final g = List.generate(9, (_) => List.filled(9, 0));
      g[0][0] = 5;
      expect(canPlace(g, 4, 0, 5), isFalse);
    });
    test('同じ3×3ブロックに同じ数字は置けない', () {
      final g = List.generate(9, (_) => List.filled(9, 0));
      g[0][0] = 5;
      expect(canPlace(g, 1, 1, 5), isFalse);
      expect(canPlace(g, 3, 3, 5), isTrue); // 別ブロックならOK
    });
    test('0（空き）は常に置ける', () {
      final g = List.generate(9, (_) => List.filled(9, 0));
      expect(canPlace(g, 0, 0, 0), isTrue);
    });
  });

  group('矛盾検出', () {
    test('重複マスを検出', () {
      final g = List.generate(9, (_) => List.filled(9, 0));
      g[0][0] = 5;
      g[0][1] = 5;
      final conflicts = findConflicts(g);
      expect(conflicts.contains(0), isTrue);
      expect(conflicts.contains(1), isTrue);
    });
    test('矛盾なしなら空', () {
      expect(findConflicts(cloneGrid(samplePuzzle)), isEmpty);
    });
  });

  group('完成判定', () {
    test('空きがあれば未完成', () {
      expect(isComplete(cloneGrid(samplePuzzle)), isFalse);
    });
    test('正しく全部埋まれば完成', () {
      // 既知の完成形（有効な数独の解の一例）
      const solved = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
      ];
      expect(isComplete(solved), isTrue);
    });
  });
}
