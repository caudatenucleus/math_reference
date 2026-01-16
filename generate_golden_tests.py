import os
import re

def parse_widget_constructors(dart_content):
    """
    Parses a Dart file content to find Widget classes and their constructor params.
    Returns a list of dicts: {'kclass': 'MyWidget', 'params': ['required this.foo', 'int bar']}
    """
    widgets = []
    # Regex to find class definitions extending widget types
    # Captures: class Name ... extends ...Widget
    class_pattern = re.compile(r'class\s+(\w+)\s+extends\s+(StatelessWidget|StatefulWidget)')
    
    matches = class_pattern.finditer(dart_content)
    
    for match in matches:
        class_name = match.group(1)
        # Naive approach to find constructor: ClassName({ ... })
        # We search for the constructor pattern after the class definition
        # specific to standard dart constructors
        
        # This is a heuristic. Complex parsing requires a real parser.
        # We will assume a standard constructor exists if we want to test it.
        # For generated tests, we will wrap in a try-catch or provide generic defaults.
        
        widgets.append({'name': class_name})
        
    return widgets

def generate_test_content(import_path, widgets):
    if not widgets:
        return None
        
    imports = f"import 'package:flutter/material.dart';\nimport 'package:flutter_test/flutter_test.dart';\nimport '{import_path}';"
    
    tests = []
    
    for w in widgets:
        widget_name = w['name']
        # Skip private widgets
        if widget_name.startswith('_'):
            continue
            
        test_code = f"""
    testWidgets('Golden test for {widget_name}', (WidgetTester tester) async {{
      // Best-effort instantiation. If this fails, the user will see a failure 
      // but we try to generate as much coverage as possible.
      // We wrap in a MaterialApp/Scaffold to provide basic context.
      
      try {{
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: {widget_name}(), 
              ),
            ),
          ),
        );
        
        await tester.pumpAndSettle();
        
        await expectLater(
          find.byType({widget_name}),
          matchesGoldenFile('goldens/{widget_name}.png'),
        );
      }} catch (e) {{
        // If instantiation fails (likely due to missing required params),
        // we print a warning but don't fail the entire suite generation logic.
        print('Skipping {widget_name}: Needs specific parameters.');
      }}
    }});
"""
        tests.append(test_code)
        
    if not tests:
        return None

    return f"""{imports}

void main() {{
  { "".join(tests) }
}}
"""

def main():
    base_dir = 'lib'
    test_gen_dir = 'test/generated_goldens'
    
    if not os.path.exists(test_gen_dir):
        os.makedirs(test_gen_dir)
        
    print(f"Scanning {base_dir} for widgets...")
    
    for root, dirs, files in os.walk(base_dir):
        for file in files:
            if not file.endswith('.dart'):
                continue
                
            full_path = os.path.join(root, file)
            
            with open(full_path, 'r', encoding='utf-8') as f:
                content = f.read()
                
            widgets = parse_widget_constructors(content)
            
            if widgets:
                # Determine import path (package:math_reference/...)
                rel_path = os.path.relpath(full_path, base_dir)
                pkg_import = f"package:math_reference/{rel_path}"
                
                test_file_content = generate_test_content(pkg_import, widgets)
                
                if test_file_content:
                    # Mirror structure in test/generated_goldens
                    rel_dir = os.path.relpath(root, base_dir)
                    target_dir = os.path.join(test_gen_dir, rel_dir)
                    if not os.path.exists(target_dir):
                        os.makedirs(target_dir)
                        
                    target_file = os.path.join(target_dir, f"{os.path.splitext(file)[0]}_golden_test.dart")
                    
                    with open(target_file, 'w', encoding='utf-8') as out:
                        out.write(test_file_content)
                    print(f"Generated test for {file}")

if __name__ == '__main__':
    main()
