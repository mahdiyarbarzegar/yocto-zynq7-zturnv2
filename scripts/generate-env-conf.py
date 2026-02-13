import os
import sys
import pathlib

project_root = ""

def find_project_root(current_path):
    current_path = pathlib.Path(current_path).resolve()
    while current_path != current_path.parent:
        if (current_path / ".project_root").is_file():
            return current_path
        current_path = current_path.parent
    return None

def determine_project_path():
    global project_root

    script_dir = pathlib.Path(__file__).parent
    project_root = find_project_root(script_dir)

    if not project_root:
        print("error: could not find yocto project root. please run this script from within your yocto project directory.")
        sys.exit(1)


determine_project_path()
env_path = f"{project_root}/scripts/devices_server.env"
conf_path = f"{project_root}/build/conf/env.conf"

if not os.path.exists(env_path):
    print(f"Error: .env file not found at: {env_path}")
    sys.exit(1)

with open(env_path) as f_in, open(conf_path, "w") as f_out:
    for line in f_in:
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, val = line.split("=", 1)
        key = key.strip()
        val = val.strip()
        f_out.write(f'{key} = "{val}"\n')

print("Writing .env file into env.conf done!")