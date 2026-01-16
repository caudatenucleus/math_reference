import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class RingVisualizer extends StatefulWidget {
  const RingVisualizer({super.key});

  @override
  State<RingVisualizer> createState() => _RingVisualizerState();
}

class _RingVisualizerState extends State<RingVisualizer> {
  int _modulus = 6; // Default to non-prime to show zero divisors
  bool _showMultiplication = true;
  Point? _hoveredCell;
  Point? _selectedCell;

  @override
  Widget build(BuildContext context) {
    final isField = _isPrime(_modulus);
    final zeroDivisors = _findZeroDivisors(_modulus);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header / Info Panel
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Integers Modulo $_modulus',
                        style: AppTheme.headingSmall.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            Icon(
                              isField
                                  ? Icons.check_circle
                                  : Icons.warning_amber_rounded,
                              size: 14,
                              color: isField
                                  ? AppTheme.accentGreen
                                  : AppTheme.accentRed,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isField
                                  ? 'FIELD (No Zero Divisors)'
                                  : 'RING (Has Zero Divisors)',
                              style: AppTheme.bodyMedium.copyWith(
                                color: isField
                                    ? AppTheme.accentGreen
                                    : AppTheme.accentRed,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ToggleButtons(
                  isSelected: [!_showMultiplication, _showMultiplication],
                  onPressed: (index) => setState(() {
                    _showMultiplication = index == 1;
                    _selectedCell = null;
                  }),
                  color: AppTheme.textSecondary,
                  selectedColor: AppTheme.accentPurple,
                  fillColor: AppTheme.accentPurple.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  constraints: const BoxConstraints(
                    minHeight: 32,
                    minWidth: 48,
                  ),
                  children: const [
                    Text('+', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('×', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),

          // Interactive Grid
          AspectRatio(
            aspectRatio: 1.1,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onPanUpdate: (details) =>
                      _handleInput(details.localPosition, constraints.biggest),
                  onTapDown: (details) =>
                      _handleInput(details.localPosition, constraints.biggest),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _RingTablePainter(
                      modulus: _modulus,
                      isMultiplication: _showMultiplication,
                      accentColor: AppTheme.accentPurple,
                      hoveredCell: _hoveredCell,
                      selectedCell: _selectedCell,
                      zeroDivisors: zeroDivisors,
                    ),
                  ),
                );
              },
            ),
          ),

          // Interactive Feedback Area
          Container(
            padding: const EdgeInsets.all(12),
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
              ),
            ),
            child: _buildFeedbackText(),
          ),

          // Modulus Slider
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Text(
                  'n = $_modulus',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontFamily: 'monospace',
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _modulus.toDouble(),
                    min: 2,
                    max: 12,
                    divisions: 10,
                    activeColor: AppTheme.accentPurple,
                    onChanged: (val) => setState(() {
                      _modulus = val.toInt();
                      _selectedCell = null;
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleInput(Offset localPosition, Size size) {
    final cellSize = size.width / (_modulus + 1);
    // Grid starts at (1,1) * cellSize due to headers
    final x = (localPosition.dx / cellSize) - 1;
    final y = (localPosition.dy / cellSize) - 1;

    if (x >= 0 && x < _modulus && y >= 0 && y < _modulus) {
      setState(() {
        _selectedCell = Point(x.floor(), y.floor());
      });
    } else {
      setState(() {
        _selectedCell = null;
      });
    }
  }

  Widget _buildFeedbackText() {
    if (_selectedCell == null) {
      if (_showMultiplication && !_isPrime(_modulus)) {
        return Text(
          'Tap a red cell to see why it makes zero!',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        );
      }
      return Text(
        'Tap any cell to inspect the operation',
        style: AppTheme.bodyMedium.copyWith(
          color: AppTheme.textSecondary,
          fontSize: 12,
        ),
      );
    }

    final int r = _selectedCell!.y;
    final int c = _selectedCell!.x;
    final int res = _showMultiplication
        ? (r * c) % _modulus
        : (r + c) % _modulus;
    final String op = _showMultiplication ? '×' : '+';

    // Highlight if it's a zero divisor relation
    final bool isZeroDivisor =
        _showMultiplication && res == 0 && r != 0 && c != 0;

    return RichText(
      text: TextSpan(
        style: AppTheme.bodyLarge,
        children: [
          TextSpan(text: '$r $op $c = '),
          TextSpan(
            text: '$res',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isZeroDivisor ? AppTheme.accentRed : AppTheme.accentPurple,
              fontSize: 20,
            ),
          ),
          TextSpan(
            text: ' (mod $_modulus)',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  bool _isPrime(int n) {
    if (n < 2) return false;
    for (int i = 2; i * i <= n; i++) {
      if (n % i == 0) return false;
    }
    return true;
  }

  Set<int> _findZeroDivisors(int n) {
    if (!_showMultiplication) return {};
    final divisors = <int>{};
    for (int i = 1; i < n; i++) {
      for (int j = 1; j < n; j++) {
        if ((i * j) % n == 0) {
          divisors.add(i);
          divisors.add(j);
        }
      }
    }
    return divisors;
  }
}

class Point {
  final int x, y;
  const Point(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      other is Point && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

class _RingTablePainter extends CustomPainter {
  final int modulus;
  final bool isMultiplication;
  final Color accentColor;
  final Point? hoveredCell;
  final Point? selectedCell;
  final Set<int> zeroDivisors;

  _RingTablePainter({
    required this.modulus,
    required this.isMultiplication,
    required this.accentColor,
    this.hoveredCell,
    this.selectedCell,
    required this.zeroDivisors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / (modulus + 1);
    final textStyle = TextStyle(
      color: Colors.white.withValues(alpha: 0.9),
      fontSize: modulus > 10 ? 10 : 12,
    );
    final headerStyle = TextStyle(
      color: accentColor,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    );

    final Paint borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke;

    final Paint highlightPaint = Paint()..style = PaintingStyle.fill;

    // Background
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.transparent);

    // Draw grid headers
    for (int i = 0; i < modulus; i++) {
      final x = (i + 1) * cellSize;
      final y = (i + 1) * cellSize;

      // Highlight zero divisor headers
      final bool isZD = zeroDivisors.contains(i);
      final TextStyle currentHeaderStyle = isZD
          ? headerStyle.copyWith(color: AppTheme.accentRed)
          : headerStyle;

      _drawCenteredText(
        canvas,
        '$i',
        Offset(x + cellSize / 2, cellSize / 2),
        currentHeaderStyle,
      );
      _drawCenteredText(
        canvas,
        '$i',
        Offset(cellSize / 2, y + cellSize / 2),
        currentHeaderStyle,
      );
    }

    // Corner Op Symbol
    _drawCenteredText(
      canvas,
      isMultiplication ? '×' : '+',
      Offset(cellSize / 2, cellSize / 2),
      headerStyle.copyWith(fontSize: 18),
    );

    // Draw Cells
    for (int r = 0; r < modulus; r++) {
      for (int c = 0; c < modulus; c++) {
        final val = isMultiplication ? (r * c) % modulus : (r + c) % modulus;
        final x = (c + 1) * cellSize;
        final y = (r + 1) * cellSize;
        final rect = Rect.fromLTWH(x, y, cellSize, cellSize);

        // Selection Highlight
        final bool isSelected =
            selectedCell != null &&
            selectedCell!.y == r &&
            selectedCell!.x == c;

        if (isSelected) {
          canvas.drawRect(
            rect,
            highlightPaint..color = accentColor.withValues(alpha: 0.5),
          );
          // Highlight row and col inputs
          canvas.drawRect(
            Rect.fromLTWH(cellSize, y, cellSize * modulus, cellSize),
            Paint()..color = accentColor.withValues(alpha: 0.1),
          );
          canvas.drawRect(
            Rect.fromLTWH(x, cellSize, cellSize, cellSize * modulus),
            Paint()..color = accentColor.withValues(alpha: 0.1),
          );
        }
        // Zero Divisor Highlight (Red)
        // If we are multiplying, result is 0, and neither input is 0 -> Zero Divisor!
        else if (isMultiplication && val == 0 && r != 0 && c != 0) {
          canvas.drawRect(
            rect,
            highlightPaint..color = AppTheme.accentRed.withValues(alpha: 0.2),
          );
        }
        // Identity Highlight (Green)
        else if (isMultiplication && val == 1) {
          canvas.drawRect(
            rect,
            highlightPaint
              ..color = AppTheme.accentGreen.withValues(alpha: 0.15),
          );
        } else if (!isMultiplication && val == 0) {
          // Additive Identity
          canvas.drawRect(
            rect,
            highlightPaint..color = AppTheme.accentGreen.withValues(alpha: 0.1),
          );
        }

        canvas.drawRect(rect, borderPaint);

        // Emphasize text if selected
        final cellTextStyle = isSelected
            ? textStyle.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: textStyle.fontSize! * 1.2,
              )
            : textStyle;

        _drawCenteredText(canvas, '$val', rect.center, cellTextStyle);
      }
    }

    // Draw outer border for grid
    canvas.drawRect(
      Rect.fromLTWH(cellSize, cellSize, cellSize * modulus, cellSize * modulus),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style,
  ) {
    final textSpan = TextSpan(text: text, style: style);
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _RingTablePainter old) {
    return old.modulus != modulus ||
        old.isMultiplication != isMultiplication ||
        old.selectedCell != selectedCell ||
        old.zeroDivisors != zeroDivisors;
  }
}
