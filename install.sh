#!/usr/bin/env bash
set -euo pipefail

PLUGIN_DIR="${HOME}/.gemini/config/plugins/superpowers"
CONFIG_DIR="${HOME}/.gemini/config"
HOOKS_FILE="${CONFIG_DIR}/hooks.json"

echo "Installing Superpowers for Antigravity..."

# 1. Clean target
if [ -d "$PLUGIN_DIR" ]; then
    rm -rf "$PLUGIN_DIR"
fi
mkdir -p "$PLUGIN_DIR"

# 2. Copy files
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
cp -r "${REPO_DIR}/skills" "$PLUGIN_DIR"
cp -r "${REPO_DIR}/hooks" "$PLUGIN_DIR"
cp "${REPO_DIR}/plugin.json" "$PLUGIN_DIR"

# Ensure execution permissions
chmod +x "$PLUGIN_DIR/hooks/session-start"

# 3. Setup hooks.json
new_command="\"$PLUGIN_DIR/hooks/session-start\""

# Run inline python script to safely merge JSON
python3 - "$HOOKS_FILE" "$new_command" << 'EOF'
import sys
import os
import json

hooks_file = sys.argv[1]
new_cmd = sys.argv[2]

new_hook = {
    "type": "command",
    "command": new_cmd,
    "async": False
}

if not os.path.exists(hooks_file):
    data = {
        "hooks": {
            "SessionStart": [
                {
                    "matcher": "startup|clear|compact",
                    "hooks": [new_hook]
                }
            ]
        }
    }
    os.makedirs(os.path.dirname(hooks_file), exist_ok=True)
    with open(hooks_file, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=2)
    print("Created new hooks.json and registered SessionStart hook.")
else:
    try:
        with open(hooks_file, 'r', encoding='utf-8') as f:
            data = json.load(f)
    except Exception as e:
        print(f"Error reading hooks.json: {e}", file=sys.stderr)
        sys.exit(1)
        
    if "hooks" not in data or data["hooks"] is None:
        data["hooks"] = {}
    if "SessionStart" not in data["hooks"] or data["hooks"]["SessionStart"] is None:
        data["hooks"]["SessionStart"] = []
        
    session_start = data["hooks"]["SessionStart"]
    already_registered = False
    matcher_group = None
    
    for group in session_start:
        if group.get("matcher") == "startup|clear|compact":
            matcher_group = group
            for h in group.get("hooks", []):
                if "session-start" in h.get("command", ""):
                    already_registered = True
                    break
            if already_registered:
                break
                
    if not already_registered:
        if matcher_group is None:
            matcher_group = {
                "matcher": "startup|clear|compact",
                "hooks": [new_hook]
            }
            session_start.append(matcher_group)
        else:
            if "hooks" not in matcher_group or matcher_group["hooks"] is None:
                matcher_group["hooks"] = []
            matcher_group["hooks"].append(new_hook)
            
        with open(hooks_file, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2)
        print("Registered SessionStart hook in existing hooks.json.")
    else:
        print("SessionStart hook already registered.")
EOF

echo "Installation completed successfully!"
