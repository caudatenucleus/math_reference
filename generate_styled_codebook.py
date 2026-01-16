import os
import base64
from pygments import highlight
from pygments.lexers import get_lexer_for_filename
from pygments.lexers.special import TextLexer
from pygments.formatters import HtmlFormatter

# Catppuccin Mocha Theme Colors (for CSS variables)
CSS_THEME = """
:root {
    --bg-color: #1e1e2e;
    --text-color: #cdd6f4;
    --header-color: #fab387;
    --code-bg: #1e1e2e;
    --border-color: #313244;
}

body {
    background-color: var(--bg-color);
    color: var(--text-color);
    font-family: 'JetBrains Mono', 'Fira Code', monospace;
    margin: 40px;
    line-height: 1.6;
}

h2 {
    color: var(--header-color);
    border-bottom: 1px solid var(--border-color);
    padding-bottom: 10px;
    margin-top: 50px;
}

.code-block {
    background-color: var(--code-bg);
    border: 1px solid var(--border-color);
    border-radius: 8px;
    padding: 20px;
    overflow-x: auto;
    margin-bottom: 20px;
}

.widget-preview {
    background-color: #11111b;
    border: 1px solid #cba6f7; /* Mauve border for widgets */
    border-radius: 8px;
    padding: 20px;
    margin-bottom: 20px;
    text-align: center;
}

.widget-preview img {
    max-width: 100%;
    border-radius: 4px;
    box-shadow: 0 4px 6px rgba(0,0,0,0.3);
}

.widget-title {
    color: #cba6f7;
    font-weight: bold;
    margin-bottom: 20px;
}

/* Method Separator */
.method-sep {
    border-top: 1px dashed var(--border-color);
    margin: 20px 0;
    opacity: 0.5;
}

/* Print optimizations */
@media print {
    body {
        margin: 0;
        background-color: #fff; /* Save ink optionally, or keep dark if requested */
        -webkit-print-color-adjust: exact;
    }
    .code-block {
        break-inside: avoid;
    }
    h2 {
        break-after: avoid;
    }
}
"""

# Mapping of file paths/names to Golden Image Paths
# Heuristic mapping based on previous tool outputs
def find_golden_image(filename):
    """
    Searches for a golden image corresponding to the given filename.
    Matches filename.dart -> filename.png in test/generated_goldens/**/goldens/
    """
    base_name = os.path.splitext(filename)[0]
    search_dirs = [
        'test/generated_goldens', 
        'test/geometry_nodes' # Keep existing manual goldens
    ]
    
    for search_dir in search_dirs:
        for root, dirs, files in os.walk(search_dir):
            if 'goldens' in root:
                # Check for direct match
                for file in files:
                    if file == f"{base_name}.png":
                        return os.path.join(root, file)
                    # Also try widget name heuristics if needed, but filename match is safest for now
                    
    return None

def get_base64_image(image_path):
    if not image_path or not os.path.exists(image_path):
        return None
    with open(image_path, "rb") as img_file:
        return base64.b64encode(img_file.read()).decode('utf-8')


def generate_html_book(target_dir, output_file):
    project_root = os.getcwd()
    
    # Custom Pygments formatter for Catppuccin-like highlighting
    # Using 'dracula' style as a close approximation provided by pygments usually, 
    # or just let formatter handle it. 'monokai' is also good for dark.
    formatter = HtmlFormatter(style='monokai', noclasses=True)
    
    html_content = [
        "<!DOCTYPE html>",
        "<html>",
        "<head>",
        "<meta charset='utf-8'>",
        "<title>Codebase Dump</title>",
        f"<style>{CSS_THEME}</style>",
        "<style>",
        formatter.get_style_defs('.highlight'),
        "</style>",
        "</head>",
        "<body>",
        "<h1>Codebase Documentation</h1>",
        "<p>Generated with Catppuccin Theme</p>"
    ]
    
    for dirpath, dirnames, filenames in os.walk(target_dir):
        dirnames.sort()
        filenames.sort()
        
        for filename in filenames:
            if filename.startswith('.'): continue
            
            full_path = os.path.join(dirpath, filename)
            relative_path = os.path.relpath(full_path, start=project_root)
            ext = os.path.splitext(filename)[1].lower()
            
            valid_extensions = {'.dart', '.yaml', '.json', '.md', '.html', '.css', '.js', '.xml', '.arb', '.frag', '.vert', '.glsl', '.py'}
            if ext not in valid_extensions and filename != 'LICENSE':
                continue
                
            # Header
            html_content.append(f"<h2>{relative_path}</h2>")
            
            # Check for Widget Screenshot
            mapped_image = find_golden_image(filename)

            if mapped_image:
                 b64 = get_base64_image(mapped_image)
                 if b64:
                     html_content.append(f"""
                     <div class="widget-preview">
                        <div class="widget-title">Widget Preview: {filename}</div>
                        <img src="data:image/png;base64,{b64}" />
                     </div>
                     """)
            
            # Code Content with Syntax Highlighting
            try:
                with open(full_path, 'r', encoding='utf-8') as infile:
                    code = infile.read()
                
                try:
                    lexer = get_lexer_for_filename(full_path)
                except:
                    lexer = TextLexer()
                
                highlighted_code = highlight(code, lexer, formatter)
                
                # Wrap
                html_content.append(f"<div class='code-block'>{highlighted_code}</div>")
                
            except Exception as e:
                print(f"Error reading {relative_path}: {e}")
    
    html_content.append("</body></html>")
    
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write("\n".join(html_content))

if __name__ == "__main__":
    print("Generating stylized HTML codebook...")
    generate_html_book('lib', 'all_code.html')
    print("Done.")
