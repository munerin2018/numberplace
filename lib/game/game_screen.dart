// =============================================================
// game_screen.dart
// ナンプレ本体（画面・入力・判定）。
//   ・空きマスをタップで選び、数字パッドで入力
//   ・最初から入っている数字は変更できない
//   ・行/列/ブロックで重複すると赤く表示
//   ・全部埋めて矛盾が無ければクリア
// 計算は logic.dart、盤面の描画は board_painter.dart に分けています。
// =============================================================

import 'package:flutter/material.dart';

import 'board_painter.dart';
import 'logic.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<List<int>> _grid;
  late List<List<bool>> _given; // 最初から入っているマス
  int? _selected; // 選択中のマス（r*9+c）

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _grid = cloneGrid(samplePuzzle);
    _given = [
      for (final row in samplePuzzle) [for (final v in row) v != 0]
    ];
    _selected = null;
    setState(() {});
  }

  // タップ位置からマスを選ぶ
  void _selectCell(Offset local, double boardSize) {
    final cell = boardSize / 9;
    final c = (local.dx / cell).floor();
    final r = (local.dy / cell).floor();
    if (r < 0 || r > 8 || c < 0 || c > 8) return;
    if (_given[r][c]) return; // 最初からの数字は選べない
    setState(() => _selected = r * 9 + c);
  }

  // 数字パッドで入力（0は消去）
  void _input(int value) {
    final sel = _selected;
    if (sel == null) return;
    final r = sel ~/ 9;
    final c = sel % 9;
    if (_given[r][c]) return;
    setState(() => _grid[r][c] = value);

    if (isComplete(_grid)) {
      // クリア通知
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('🎉 クリア！'),
            content: const Text('数独を完成させました！'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _reset();
                },
                child: const Text('もう一度'),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final conflicts = findConflicts(_grid);
    return Scaffold(
      appBar: AppBar(
        title: const Text('ナンプレ'),
        actions: [
          IconButton(onPressed: _reset, icon: const Icon(Icons.refresh), tooltip: 'リセット'),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            // 盤面は空いている高さに合わせて正方形で表示
            Expanded(child: Center(child: _buildBoard(conflicts))),
            const SizedBox(height: 16),
            _buildNumberPad(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(Set<int> conflicts) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          // 正方形の一辺（幅＝高さ）に合わせてタップ座標を計算する
          builder: (context, constraints) {
            final boardSize = constraints.maxWidth;
            return GestureDetector(
              onTapDown: (d) => _selectCell(d.localPosition, boardSize),
              child: CustomPaint(
                painter: BoardPainter(
                  grid: _grid,
                  given: _given,
                  conflicts: conflicts,
                  selected: _selected,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // 1〜9 と消去ボタン
  Widget _buildNumberPad() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (int n = 1; n <= 9; n++)
            SizedBox(
              width: 56,
              height: 56,
              child: ElevatedButton(
                onPressed: () => _input(n),
                style: ElevatedButton.styleFrom(padding: EdgeInsets.zero),
                child: Text('$n', style: const TextStyle(fontSize: 22)),
              ),
            ),
          SizedBox(
            width: 56,
            height: 56,
            child: ElevatedButton(
              onPressed: () => _input(0),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: Colors.grey.shade300,
                foregroundColor: Colors.black,
              ),
              child: const Icon(Icons.backspace),
            ),
          ),
        ],
      ),
    );
  }
}
