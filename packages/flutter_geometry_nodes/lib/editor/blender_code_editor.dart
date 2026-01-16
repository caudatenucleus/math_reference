import 'dart:async';
import 'package:flutter/material.dart';
import 'package:blender_flutter/blender_flutter.dart';

class BlenderCodeEditor extends StatefulWidget {
  final BlenderObject? targetEntity;
  final String initialCode;

  const BlenderCodeEditor({
    super.key,
    this.targetEntity,
    this.initialCode = 'mesh.sphere(radius=1.0)',
    this.onCompile,
  });

  final Function(String)? onCompile;

  @override
  State<BlenderCodeEditor> createState() => _BlenderCodeEditorState();
}

class _BlenderCodeEditorState extends State<BlenderCodeEditor> {
  late _LininSyntaxController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = _LininSyntaxController(text: widget.initialCode);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 50), () {
      _compileAndPush(value);
    });
  }

  Future<void> _compileAndPush(String source) async {
    // 1. Transpile (Logic simulation)
    // final dartCode = _transpiler.transpile(source);

    // 2. Hot-Swap via FFI
    debugPrint("Hot-Swapping Logic: $source");
    widget.onCompile?.call(source);
    // BlenderBridge().updateEntityLogic(widget.targetEntity.ptr, source);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E),
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Container(
            color: const Color(0xFF2C2C2C),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: const Row(
              children: [
                Text("Linin Script", style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              maxLines: null,
              style: const TextStyle(
                fontFamily: 'Monospace',
                fontSize: 14,
                color: Color(0xFFE0E0E0),
              ),
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }
}

class _LininSyntaxController extends TextEditingController {
  _LininSyntaxController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<TextSpan> children = [];
    final pattern = RegExp(
      r'\b(var|mesh|func)\b|\b(sin|cos|tan)\b|("[^"]*")|(\d+\.?\d*)',
    );

    text.splitMapJoin(
      pattern,
      onMatch: (Match match) {
        TextStyle? tokenStyle;
        String token = match[0]!;

        if (RegExp(r'\b(var|mesh|func)\b').hasMatch(token)) {
          tokenStyle = const TextStyle(
            color: Color(0xFF569CD6),
          ); // Keyword Blue
        } else if (RegExp(r'\b(sin|cos|tan)\b').hasMatch(token)) {
          tokenStyle = const TextStyle(
            color: Color(0xFFDCDCAA),
          ); // Function Yellow
        } else if (token.startsWith('"')) {
          tokenStyle = const TextStyle(
            color: Color(0xFFCE9178),
          ); // String Orange
        } else if (RegExp(r'(\d+\.?\d*)').hasMatch(token)) {
          tokenStyle = const TextStyle(
            color: Color(0xFFB5CEA8),
          ); // Number Green
        }

        children.add(TextSpan(text: token, style: style?.merge(tokenStyle)));
        return token;
      },
      onNonMatch: (String text) {
        children.add(TextSpan(text: text, style: style));
        return text;
      },
    );

    return TextSpan(style: style, children: children);
  }
}
