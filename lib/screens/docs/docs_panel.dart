import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

/// Documentation Panel that renders markdown beautifully.
/// Used for Linin Docs, Blender Flutter User Guide, Geometry Node Guides, etc.
class DocsPanel extends StatefulWidget {
  final String title;
  final VoidCallback? onClose;

  const DocsPanel({super.key, this.title = 'Documentation', this.onClose});

  @override
  State<DocsPanel> createState() => _DocsPanelState();
}

class _DocsPanelState extends State<DocsPanel> {
  String _selectedDoc = 'Guides';

  final Map<String, String> _docs = {
    'Guides': DocsContent.blenderGuide,
    'Linin Reference': DocsContent.lininDocs,
    'Geometry Nodes': DocsContent.geometryNodeGuide,
    'Viewport Controls': DocsContent.viewportGuide,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          color: const Color(0xFF2B2D31),
          child: Row(
            children: [
              // Topic Selector
              DropdownButton<String>(
                value: _selectedDoc,
                dropdownColor: const Color(0xFF2B2D31),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontFamily: 'Inter',
                ),
                underline: const SizedBox(),
                icon: const Icon(
                  Icons.arrow_drop_down,
                  color: Colors.white54,
                  size: 16,
                ),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedDoc = newValue;
                    });
                  }
                },
                items: _docs.keys.map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
              const Spacer(),
              if (widget.onClose != null)
                IconButton(
                  icon: const Icon(Icons.close, size: 14),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: widget.onClose,
                ),
            ],
          ),
        ),
        // Markdown Content
        Expanded(
          child: Markdown(
            data: _docs[_selectedDoc] ?? '',
            styleSheet: _buildMarkdownStyleSheet(context),
            selectable: true,
          ),
        ),
      ],
    );
  }

  MarkdownStyleSheet _buildMarkdownStyleSheet(BuildContext context) {
    return MarkdownStyleSheet(
      p: const TextStyle(
        color: Color(0xFFDFE1E5),
        fontSize: 13,
        height: 1.6,
        fontFamily: 'Inter',
      ),
      h1: const TextStyle(
        color: Color(0xFFDFE1E5),
        fontSize: 20,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
      h2: const TextStyle(
        color: Color(0xFFDFE1E5),
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
      h3: const TextStyle(
        color: Color(0xFFDFE1E5),
        fontSize: 14,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
      code: const TextStyle(
        color: Color(0xFF6A8759),
        backgroundColor: Color(0xFF2B2D30),
        fontFamily: 'JetBrains Mono',
        fontSize: 12,
      ),
      codeblockDecoration: BoxDecoration(
        color: const Color(0xFF2B2D30),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF4E5155)),
      ),
      blockquoteDecoration: BoxDecoration(
        color: const Color(0xFF3574F0).withValues(alpha: 0.1),
        border: const Border(
          left: BorderSide(color: Color(0xFF3574F0), width: 3),
        ),
      ),
      listBullet: const TextStyle(color: Color(0xFF3574F0)),
      horizontalRuleDecoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF4E5155))),
      ),
    );
  }
}

/// Placeholder docs content for different guide types
class DocsContent {
  static const String lininDocs = '''
# Linin Editor Reference

## Overview
The Linin Editor provides a powerful text-based interface for creating and editing mathematical expressions.

## Keyboard Shortcuts
- `Ctrl+Enter` - Execute expression
- `Ctrl+Space` - Auto-complete
- `Ctrl+/` - Toggle comment

## Syntax
```linin
// Define a function
f(x) = x^2 + 2x + 1

// Evaluate
f(3) // Returns 16
```
''';

  static const String blenderGuide = '''
# Blender Flutter User Guide

## Getting Started
Welcome to the Blender Flutter integration. This guide will help you get started with geometry nodes in Flutter.

## Concepts
- **Nodes**: Building blocks of procedural geometry
- **Sockets**: Connection points for data flow
- **Groups**: Reusable node configurations
''';

  static const String geometryNodeGuide = '''
# Geometry Node Guides

## Primitives
- Cube
- Sphere
- Cylinder
- Torus

## Transformations
- Translate
- Rotate
- Scale
- Transform Matrix

## Operations
- Boolean (Union, Intersection, Difference)
- Extrude
- Bevel
''';

  static const String viewportGuide = '''
# Viewport Guides

## Navigation
- **Orbit**: Middle mouse button
- **Pan**: Shift + Middle mouse
- **Zoom**: Scroll wheel

## Views
- Front (Numpad 1)
- Right (Numpad 3)
- Top (Numpad 7)
- Perspective (Numpad 5 toggle)
''';
}
