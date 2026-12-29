import os
import re

root_dir = r'c:\Users\Ngokel\Desktop\en\designed\wallpaper\aura_wallpaper\packages\pyro_hetu_script_engine\lib\src'

def fix_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # 1. Remove HTEntity entity from start of parameter list
    content = re.sub(r'\(HTEntity\s+entity,\s*\{', '({', content)
    
    # 2. Remove HTEntity entity from mid of parameter list
    content = re.sub(r',\s*HTEntity\s+entity,\s*\{', ', {', content)
    
    # 3. Remove typeArgs related stuff
    content = re.sub(r'List<HTType>\s+typeArgs\s*=\s*const\s*\[\],?', '', content)
    content = re.sub(r'typeArgs\s*=\s*const\s*\[\],?', '', content)
    content = re.sub(r'typeArgs,?', '', content)

    # 4. Clean up trailing commas in named parameter lists
    content = re.sub(r',\s*\}', ' }', content)
    content = re.sub(r'\{\s*,', '{', content)

    # 5. Handle HttpClient specifically since it had some special cases
    # (Actually the regex above should handle it)

    with open(file_path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(content)

for root, dirs, files in os.walk(root_dir):
    for file in files:
        if file.endswith('.dart'):
            print(f'Fixing {file}...')
            fix_file(os.path.join(root, file))
