import 'dart:io';

void main() {
  // Assumes running from packages/blender_flutter/
  final headerFile = File('../blender_flutter_engine/include/blender_types.h');
  if (!headerFile.existsSync()) {
    stderr.writeln('Error: blender_types.h not found at ${headerFile.path}');
    exit(1);
  }

  final content = headerFile.readAsStringSync();

  // Regex to find BLENDER_API declarations
  final regex = RegExp(r'BLENDER_API\s+(\w+(?:\s*\*+)?)\s+(\w+)\((.*)\);');

  final matches = regex.allMatches(content);

  final buffer = StringBuffer();
  buffer.writeln("// AUTO-GENERATED BINDINGS (Blender Protocol)");
  buffer.writeln("import 'dart:ffi';");
  buffer.writeln("import 'package:ffi/ffi.dart';");
  buffer.writeln("");

  buffer.writeln("class BlenderBindings {");
  buffer.writeln("  final DynamicLibrary _dylib;");
  buffer.writeln("  BlenderBindings(this._dylib);");
  buffer.writeln("");

  for (final match in matches) {
    final cReturnType = match.group(1)!.trim();
    final funcName = match.group(2)!.trim();
    final argsRaw = match.group(3)!.trim();

    final dartReturnType = _mapCTypeToDart(cReturnType);
    final ffiReturnType = _mapCTypeToFFI(cReturnType);

    // Parse Args
    final argsList = _parseArgs(argsRaw);
    final dartArgs =
        argsList.map((a) => "${_mapCTypeToDart(a.type)} ${a.name}").join(', ');
    final ffiArgs = argsList.map((a) => _mapCTypeToFFI(a.type)).join(', ');

    buffer.writeln("  // $funcName");
    buffer.writeln("  late final _$funcName = _dylib.lookupFunction<");
    buffer.writeln("      $ffiReturnType Function($ffiArgs),");
    buffer.writeln("      $dartReturnType Function($ffiArgs)>('$funcName');");
    buffer.writeln("");
    buffer.writeln("  $dartReturnType $funcName($dartArgs) {");
    buffer.writeln(
      "    return _$funcName(${argsList.map((a) => a.name).join(', ')});",
    );
    buffer.writeln("  }");
    buffer.writeln("");
  }

  buffer.writeln("}");

  File(
    'lib/src/ffi/generated_bindings.dart',
  ).writeAsStringSync(buffer.toString());
  stdout.writeln('Generated lib/src/ffi/generated_bindings.dart');
}

class Arg {
  final String type;
  final String name;
  Arg(this.type, this.name);
}

List<Arg> _parseArgs(String raw) {
  if (raw.isEmpty || raw == 'void') return [];
  return raw.split(',').map((s) {
    final parts = s.trim().split(RegExp(r'\s+'));
    final name = parts.last;
    final type = parts.sublist(0, parts.length - 1).join(' ');
    return Arg(type, name);
  }).toList();
}

String _mapCTypeToFFI(String cType) {
  if (cType == 'void') return 'Void';
  if (cType == 'int') return 'Int32';
  if (cType == 'float') return 'Float';
  if (cType == 'size_t') return 'Size';
  if (cType.contains('*')) return 'Pointer';
  return 'Void'; // Fallback
}

String _mapCTypeToDart(String cType) {
  if (cType == 'void') return 'void';
  if (cType == 'int') return 'int';
  if (cType == 'float') return 'double';
  if (cType == 'size_t') return 'int';
  if (cType.contains('*')) return 'Pointer';
  return 'void';
}
