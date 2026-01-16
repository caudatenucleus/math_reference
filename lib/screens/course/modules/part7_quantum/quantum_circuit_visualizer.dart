import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class QuantumCircuitVisualizer extends StatefulWidget {
  const QuantumCircuitVisualizer({super.key});

  @override
  State<QuantumCircuitVisualizer> createState() =>
      _QuantumCircuitVisualizerState();
}

class _QuantumCircuitVisualizerState extends State<QuantumCircuitVisualizer> {
  final List<String> _gates = []; // ordered list of gates on the wire

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                constraints: const BoxConstraints(minWidth: 300),
                height: 200,
                child: CustomPaint(
                  painter: _CircuitPainter(gates: _gates),
                  size: Size(_gates.length * 60.0 + 100, 200),
                ),
              ),
            ),
          ),
        ),
        _buildPalette(),
      ],
    );
  }

  Widget _buildPalette() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.cardDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Gate Palette", style: AppTheme.headingSmall),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildGateBtn("H", Colors.purple),
              _buildGateBtn("X", Colors.orange),
              _buildGateBtn("Z", Colors.green),
              _buildGateBtn("CNOT", Colors.blue),
              IconButton(
                onPressed: () => setState(() => _gates.clear()),
                icon: const Icon(Icons.delete, color: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGateBtn(String name, Color color) {
    return GestureDetector(
      onTap: () => setState(() => _gates.add(name)),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            name,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  final List<String> gates;

  _CircuitPainter({required this.gates});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.textSecondary
      ..strokeWidth = 2;

    final centerY = size.height / 2;

    // Draw wire
    canvas.drawLine(Offset(0, centerY), Offset(size.width, centerY), paint);

    // Draw Gates
    double x = 50;
    for (var gate in gates) {
      final rect = Rect.fromCenter(
        center: Offset(x, centerY),
        width: 40,
        height: 40,
      );
      final gatePaint = Paint()..style = PaintingStyle.fill;

      Color gateColor = Colors.grey;
      if (gate == "H") gateColor = Colors.purple;
      if (gate == "X") gateColor = Colors.orange;
      if (gate == "Z") gateColor = Colors.green;
      if (gate == "CNOT") gateColor = Colors.blue;

      gatePaint.color = gateColor.withValues(alpha: 0.2);
      canvas.drawRect(rect, gatePaint);

      gatePaint.style = PaintingStyle.stroke;
      gatePaint.color = gateColor;
      canvas.drawRect(rect, gatePaint);

      final textSpan = TextSpan(
        text: gate,
        style: TextStyle(color: gateColor, fontWeight: FontWeight.bold),
      );
      final tp = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      tp.layout();
      tp.paint(canvas, Offset(x - tp.width / 2, centerY - tp.height / 2));

      x += 60;
    }
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter oldDelegate) => true;
}
