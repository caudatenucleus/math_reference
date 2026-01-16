import os

def generate_markdown(target_dir, output_file):
    project_root = os.getcwd()
    
    with open(output_file, 'w', encoding='utf-8') as outfile:
        outfile.write(f"# All Code from {target_dir}\n\n")
        
        for dirpath, dirnames, filenames in os.walk(target_dir):
            # Sort to ensure consistent order
            dirnames.sort()
            filenames.sort()
            
            for filename in filenames:
                # Skip hidden files
                if filename.startswith('.'):
                    continue
                    
                full_path = os.path.join(dirpath, filename)
                relative_path = os.path.relpath(full_path, start=project_root)
                
                # Check for likely binary or non-code files by extension
                ext = os.path.splitext(filename)[1].lower()
                
                # Allow-list relative to "all the code we have in our lib folder"
                # mostly dart, but good to cover others just in case.
                valid_extensions = {
                    '.dart', '.yaml', '.json', '.md', '.txt', 
                    '.html', '.css', '.js', '.xml', '.arb', '.frag', '.vert', '.glsl'
                }
                
                if ext not in valid_extensions and filename != 'LICENSE':
                    continue
                
                try:
                    with open(full_path, 'r', encoding='utf-8') as infile:
                        content = infile.read()
                        
                    outfile.write(f"## {relative_path}\n\n")
                    
                    # Determine language for syntax highlighting
                    lang = ext[1:] if ext else ''
                    if lang == 'arb': lang = 'json'
                    if lang in ['vert', 'frag']: lang = 'glsl'
                    
                    outfile.write(f"```{lang}\n")
                    outfile.write(content)
                    # Ensure file ends with newline in the block
                    if content and not content.endswith('\n'):
                        outfile.write('\n')
                    outfile.write("```\n\n")
                    outfile.write("---\n\n")
                    
                except Exception as e:
                    print(f"Skipping {relative_path}: {e}")

if __name__ == "__main__":
    target_directory = 'lib'
    output_filename = 'all_lib_code.md'
    
    print(f"Generating {output_filename} from {target_directory}...")
    generate_markdown(target_directory, output_filename)
    print("Done.")
