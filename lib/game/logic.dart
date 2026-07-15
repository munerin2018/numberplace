// =============================================================
// logic.dart
// ナンプレ（数独）の計算部分（純粋なロジック）。
//   ・ある数字をそのマスに置けるか（行・列・3×3ブロックで重複しないか）
//   ・盤面の矛盾（重複）しているマスを見つける
//   ・盤面が完成しているか
// 盤面は 9×9 の二次元配列（0 は空きマス）で表します。
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

// 例題（0 が空きマス）。プレイヤーが埋めていく。
const List<List<int>> samplePuzzle = [
  [5, 3, 0, 0, 7, 0, 0, 0, 0],
  [6, 0, 0, 1, 9, 5, 0, 0, 0],
  [0, 9, 8, 0, 0, 0, 0, 6, 0],
  [8, 0, 0, 0, 6, 0, 0, 0, 3],
  [4, 0, 0, 8, 0, 3, 0, 0, 1],
  [7, 0, 0, 0, 2, 0, 0, 0, 6],
  [0, 6, 0, 0, 0, 0, 2, 8, 0],
  [0, 0, 0, 4, 1, 9, 0, 0, 5],
  [0, 0, 0, 0, 8, 0, 0, 7, 9],
];

// 盤面のコピーを作る（元を壊さないため）。
List<List<int>> cloneGrid(List<List<int>> grid) =>
    [for (final row in grid) List<int>.from(row)];

// (r,c) に val を置いたとき、行・列・3×3ブロックで重複しないか。
// （自分自身のマスは除いて判定する）
bool canPlace(List<List<int>> grid, int r, int c, int val) {
  if (val == 0) return true; // 空きにするのは常にOK

  // 同じ行
  for (int x = 0; x < 9; x++) {
    if (x != c && grid[r][x] == val) return false;
  }
  // 同じ列
  for (int y = 0; y < 9; y++) {
    if (y != r && grid[y][c] == val) return false;
  }
  // 同じ3×3ブロック
  final br = (r ~/ 3) * 3;
  final bc = (c ~/ 3) * 3;
  for (int y = br; y < br + 3; y++) {
    for (int x = bc; x < bc + 3; x++) {
      if ((y != r || x != c) && grid[y][x] == val) return false;
    }
  }
  return true;
}

// 盤面の中で「重複していて矛盾している」マスの集合を返す。
// 各要素は r*9+c のインデックス。
Set<int> findConflicts(List<List<int>> grid) {
  final conflicts = <int>{};
  for (int r = 0; r < 9; r++) {
    for (int c = 0; c < 9; c++) {
      final v = grid[r][c];
      if (v == 0) continue;
      if (!canPlace(grid, r, c, v)) {
        conflicts.add(r * 9 + c);
      }
    }
  }
  return conflicts;
}

// 盤面が完成しているか（空きマスが無く、矛盾も無い）。
bool isComplete(List<List<int>> grid) {
  for (final row in grid) {
    for (final v in row) {
      if (v == 0) return false; // 空きが残っている
    }
  }
  return findConflicts(grid).isEmpty;
}
