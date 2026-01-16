#!/usr/bin/env python3
"""
Export Script: Concatenates all Dart source files into a single text file.
Creates a comprehensive code dump for documentation/archival purposes.

Usage:
    python export_all_code.py
    
Output:
    docs/all_code_export.txt
"""

import os
from pathlib import Path
from datetime import datetime

# Configuration
PROJECT_ROOT = Path(__file__).parent
OUTPUT_FILE = PROJECT_ROOT / "docs" / "all_code_export.txt"
LIB_DIR = PROJECT_ROOT / "lib"

# File categories for organized output
CATEGORIES = {
    "Core - Visualizers": "lib/core/visualizers",
    "Core - Rendering": "lib/core/rendering",
    "Core - Models": "lib/core/models",
    "Core - Theme": "lib/core/theme",
    "Core - Other": "lib/core",
    "Geometry Nodes - Core": "lib/screens/geometry_nodes/core",
    "Geometry Nodes - Rendering": "lib/screens/geometry_nodes/rendering",
    "Geometry Nodes - Other": "lib/screens/geometry_nodes",
    "Course - Phase 1 (Groups)": "lib/screens/course/modules/phase1_groups",
    "Course - Phase 2 (Metrics)": "lib/screens/course/modules/phase2_metrics",
    "Course - Phase 3 (Linear)": "lib/screens/course/modules/phase3_linear",
    "Course - Phase 4 (Rings)": "lib/screens/course/modules/phase4_rings",
    "Course - Phase 5 (Topology)": "lib/screens/course/modules/phase5_topology",
    "Course - Phase 6 (Complex)": "lib/screens/course/modules/phase6_complex",
    "Course - Phase 7 (Calculus)": "lib/screens/course/modules/phase7_calculus",
    "Course - Phase 8 (Number Theory)": "lib/screens/course/modules/phase8_number_theory",
    "Course - Phase 9 (Alg Topology)": "lib/screens/course/modules/phase9_alg_topology",
    "Course - Phase 10 (Category)": "lib/screens/course/modules/phase10_category",
    "Course - Phase 11 (Diff Geom)": "lib/screens/course/modules/phase11_diff_geom",
    "Course - Phase 12 (Alg Geom)": "lib/screens/course/modules/phase12_alg_geom",
    "Course - Phase 13 (Set Theory)": "lib/screens/course/modules/phase13_set_theory",
    "Course - Quantum": "lib/screens/course/modules/part7_quantum",
    "Calculus": "lib/screens/calculus",
    "Integration": "lib/screens/integration",
    "Trigonometry": "lib/screens/trigonometry",
    "Hyperbolic": "lib/screens/hyperbolic",
    "Radicals": "lib/screens/radicals",
    "Exponential": "lib/screens/exponential",
    "Napkin Visualizers": "lib/screens/napkin/visualizers",
    "Napkin - Other": "lib/screens/napkin",
    "Shell": "lib/screens/shell",
    "Other Screens": "lib/screens",
    "Widgets": "lib/widgets",
    "Main": "lib",
}

def get_dart_files(directory: Path) -> list[Path]:
    """Get all .dart files in directory (non-recursive for this level)."""
    if not directory.exists():
        return []
    return sorted([f for f in directory.iterdir() if f.suffix == '.dart' and f.is_file()])

def count_lines(file_path: Path) -> int:
    """Count lines in a file."""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            return sum(1 for _ in f)
    except:
        return 0

def main():
    print("=" * 60)
    print("Math Reference - Code Export Script")
    print("=" * 60)
    
    # Ensure output directory exists
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    
    # Track statistics
    total_files = 0
    total_lines = 0
    processed_files = set()
    
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as out:
        # Header
        out.write("=" * 80 + "\n")
        out.write("MATH REFERENCE - COMPLETE CODE EXPORT\n")
        out.write("=" * 80 + "\n")
        out.write(f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
        out.write(f"Project: {PROJECT_ROOT}\n")
        out.write("=" * 80 + "\n\n")
        
        # Table of Contents
        out.write("TABLE OF CONTENTS\n")
        out.write("-" * 40 + "\n\n")
        
        toc_entries = []
        
        # Process each category
        for category, rel_path in CATEGORIES.items():
            dir_path = PROJECT_ROOT / rel_path
            files = get_dart_files(dir_path)
            # Only include files not already processed
            files = [f for f in files if f not in processed_files]
            if files:
                toc_entries.append((category, files))
                for f in files:
                    out.write(f"  [{category}] {f.name}\n")
                    processed_files.add(f)
        
        out.write("\n" + "=" * 80 + "\n\n")
        
        # Process each category's files
        for category, files in toc_entries:
            out.write("\n")
            out.write("#" * 80 + "\n")
            out.write(f"# CATEGORY: {category}\n")
            out.write("#" * 80 + "\n\n")
            
            for file_path in files:
                lines = count_lines(file_path)
                total_files += 1
                total_lines += lines
                
                # File header
                out.write("-" * 80 + "\n")
                out.write(f"FILE: {file_path.relative_to(PROJECT_ROOT)}\n")
                out.write(f"LINES: {lines}\n")
                out.write("-" * 80 + "\n\n")
                
                # File contents
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        content = f.read()
                        out.write(content)
                        if not content.endswith('\n'):
                            out.write('\n')
                except Exception as e:
                    out.write(f"// ERROR reading file: {e}\n")
                
                out.write("\n")
                
                print(f"  Exported: {file_path.name} ({lines} lines)")
        
        # Summary
        out.write("\n" + "=" * 80 + "\n")
        out.write("EXPORT SUMMARY\n")
        out.write("=" * 80 + "\n")
        out.write(f"Total Files: {total_files}\n")
        out.write(f"Total Lines: {total_lines:,}\n")
        out.write(f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
        out.write("=" * 80 + "\n")
    
    print()
    print("=" * 60)
    print(f"Export complete!")
    print(f"  Files: {total_files}")
    print(f"  Lines: {total_lines:,}")
    print(f"  Output: {OUTPUT_FILE}")
    print("=" * 60)

if __name__ == "__main__":
    main()
