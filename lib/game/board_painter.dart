// =============================================================
// board_painter.dart
// ナンプレ盤面の描画担当（CustomPainter）。
//   ・9×9のマスと、3×3ブロックの太線
//   ・最初から入っている数字（黒）／自分で入れた数字（青）
//   ・選択中のマス（薄い色）／矛盾マス（赤）
// タップ座標→マスの変換は game_screen.dart 側で行います。
// =============================================================

import 'package:flutter/material.dart';

class BoardPainter extends CustomPainter {
  final List<List<int>> grid; // 現在の盤面
  final List<List<bool>> given; // 最初から入っているマス
  final Set<int> conflicts; // 矛盾しているマス（r*9+c）
  final int? selected; // 選択中のマス（r*9+c）

  BoardPainter({
    required this.grid,
    required this.given,
    required this.conflicts,
    required this.selected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 9;

    // 背景
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    // 選択マスのハイライト
    if (selected != null) {
      final r = selected! ~/ 9;
      final c = selected! % 9;
      canvas.drawRect(
        Rect.fromLTWH(c * cell, r * cell, cell, cell),
        Paint()..color = Colors.amber.withValues(alpha: 0.3),
      );
    }

    // 数字
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final v = grid[r][c];
        if (v == 0) continue;
        final isConflict = conflicts.contains(r * 9 + c);
        final color = isConflict
            ? Colors.red
            : (given[r][c] ? Colors.black : Colors.blue);
        _drawNumber(canvas, v, c * cell, r * cell, cell, color);
      }
    }

    // 罫線
    for (int i = 0; i <= 9; i++) {
      final thick = i % 3 == 0; // 3マスごとに太線
      final paint = Paint()
        ..color = thick ? Colors.black : Colors.black38
        ..strokeWidth = thick ? 2.5 : 1;
      canvas.drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), paint);
      canvas.drawLine(Offset(0, i * cell), Offset(size.width, i * cell), paint);
    }
  }

  void _drawNumber(Canvas canvas, int v, double x, double y, double cell, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: '$v',
        style: TextStyle(
            color: color, fontSize: cell * 0.6, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x + (cell - tp.width) / 2, y + (cell - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
