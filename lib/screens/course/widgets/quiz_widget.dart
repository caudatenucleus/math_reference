import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class QuizWidget extends StatefulWidget {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizWidget({
    super.key,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  @override
  State<QuizWidget> createState() => _QuizWidgetState();
}

class _QuizWidgetState extends State<QuizWidget> {
  int? _selectedIndex;
  bool _isSubmitted = false;

  void _submit() {
    setState(() {
      _isSubmitted = true;
    });
  }

  void _reset() {
    setState(() {
      _selectedIndex = null;
      _isSubmitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isCorrect = _selectedIndex == widget.correctIndex;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isSubmitted
              ? (isCorrect ? Colors.green : Colors.redAccent)
              : Colors.blueGrey.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.quiz,
                color: _isSubmitted
                    ? (isCorrect ? Colors.green : Colors.redAccent)
                    : AppTheme.accentCyan,
              ),
              const SizedBox(width: 8),
              Text(
                "Problem",
                style: AppTheme.headingSmall.copyWith(fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.question,
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
          const SizedBox(height: 16),
          RadioGroup<int>(
            groupValue: _selectedIndex,
            onChanged: (val) {
              if (!_isSubmitted) {
                setState(() => _selectedIndex = val);
              }
            },
            child: Column(
              children: List.generate(widget.options.length, (index) {
                return RadioListTile<int>(
                  value: index,
                  title: Text(
                    widget.options[index],
                    style: const TextStyle(color: Colors.white70),
                  ),
                  fillColor: WidgetStateProperty.all(AppTheme.accentCyan),
                  contentPadding: EdgeInsets.zero,
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          if (_isSubmitted)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCorrect
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.redAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCorrect ? "Correct!" : "Incorrect.",
                    style: TextStyle(
                      color: isCorrect ? Colors.green : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.explanation,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (!_isSubmitted)
            ElevatedButton(
              onPressed: _selectedIndex != null ? _submit : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: Colors.black,
              ),
              child: const Text("Check Answer"),
            )
          else
            TextButton(
              onPressed: _reset,
              child: const Text(
                "Try Again",
                style: TextStyle(color: AppTheme.accentCyan),
              ),
            ),
        ],
      ),
    );
  }
}
