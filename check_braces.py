
import sys

def check_structure(filename):
    with open(filename, 'r') as f:
        lines = f.readlines()

    depth = 0
    stack = []
    
    print(f"Analyzing {filename}...")
    
    for i, line in enumerate(lines):
        line_num = i + 1
        stripped = line.strip()
        
        # Simple parser for braces (ignores strings/comments for now, roughly)
        # Assuming code is formatted enough that we don't have braces in strings often in this file
        
        for char in line:
            if char == '{':
                depth += 1
                stack.append(line_num)
            elif char == '}':
                depth -= 1
                if stack:
                    stack.pop()
        
        if line_num == 891: # The supposed end of _GeometryRenderTabState
            print(f"Line 891: Depth is {depth}")
            if depth != 0:
                 print(f"Stack suggests open braces from lines: {stack[-5:]}")

    if depth != 0:
        print(f"Values at EOF: Depth {depth}")
        print(f"Unclosed braces opened at: {stack}")
    else:
        print("File is balanced!")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python check_braces.py <file>")
        sys.exit(1)
    check_structure(sys.argv[1])
