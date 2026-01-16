import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class StatusBar extends StatelessWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24, // Standard status bar height
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF2B2B2B), // Darker generic status bar color
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // 1. LEFT: Keymap Info
          Flexible(
            flex: 2,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  _MouseShortcut(button: 'LMB', action: 'Select'),
                  SizedBox(width: 12),
                  _MouseShortcut(button: 'Alt LMB', action: 'Rotate'),
                  SizedBox(width: 12),
                  _MouseShortcut(button: 'Shift Alt LMB', action: 'Pan'),
                  SizedBox(width: 12),
                  _MouseShortcut(button: 'Scroll', action: 'Zoom'),
                ],
              ),
            ),
          ),

          const Spacer(),

          // 2. MIDDLE: Status Messages
          const Flexible(
            child: Text(
              'Ready',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const Spacer(),

          // 3. RIGHT: Resource Info
          Flexible(
            flex: 2,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true, // Scroll from right
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: const [
                  _ResourceStat(label: 'Verts', value: '0'),
                  SizedBox(width: 12),
                  _ResourceStat(label: 'Faces', value: '0'),
                  SizedBox(width: 12),
                  _ResourceStat(label: 'Mem', value: '42.0 MB'),
                  SizedBox(width: 12),
                  Text(
                    'v1.0.0',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MouseShortcut extends StatelessWidget {
  final String button;
  final String action;

  const _MouseShortcut({required this.button, required this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          button,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          action,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}

class _ResourceStat extends StatelessWidget {
  final String label;
  final String value;

  const _ResourceStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
        Text(
          value,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11),
        ),
      ],
    );
  }
}
