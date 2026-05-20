# Spec: Superpowers Installer for Antigravity

This spec describes the design and implementation of a repository containing a structured "Superpowers" skill library coupled with easy-to-use cross-platform installation scripts specifically for the Antigravity environment.

## Goal
To package the superpowers plugin structure (including its skill definitions and startup hooks) into a shareable repository with automated installation scripts. This enables users to configure superpowers on Windows, macOS, or Linux with a single command.

## Folder Structure
The repository will be structured as follows:
```text
superpowers-antigravity-installer/
├── skills/                     # Core skill files (brainstorming, tdd, etc.)
│   ├── brainstorming/SKILL.md
│   ├── test-driven-development/SKILL.md
│   └── ...
├── hooks/                      # Hooks for session start
│   ├── run-hook.cmd            # Windows batch wrapper
│   └── session-start           # Bash hook script
├── plugin.json                 # Antigravity plugin manifest
├── install.ps1                 # Windows PowerShell Installer
├── install.sh                  # macOS/Linux Bash Installer
└── README.md                   # Setup and usage instructions
```

## Installation Logic

### Windows (`install.ps1`)
1. Determine the target plugin directory: `$HOME\.gemini\config\plugins\superpowers`.
2. Clear any existing files in the target directory to ensure a clean copy.
3. Copy `skills/`, `hooks/`, and `plugin.json` from the repository to the target directory.
4. Verify or configure `$HOME\.gemini\config\hooks.json`:
   - If missing, create a new `hooks.json` specifying the `SessionStart` hook running `run-hook.cmd session-start`.
   - If present, parse it using `ConvertFrom-Json`, check if the command exists in `SessionStart`, append it if missing, and save it back using `ConvertTo-Json`.

### macOS/Linux (`install.sh`)
1. Determine the target plugin directory: `~/.gemini/config/plugins/superpowers`.
2. Clear any existing files in the target directory.
3. Copy `skills/`, `hooks/`, and `plugin.json` to the target directory.
4. Set execution permissions for hook scripts: `chmod +x hooks/session-start`.
5. Verify or configure `~/.gemini/config/hooks.json`:
   - If missing, create it.
   - If present, use a python3 script inline to safely parse and merge the SessionStart hook configuration.

## Verification
- Successful execution of `install.ps1` should create the plugin directories and correctly configure `hooks.json` in the user's config directory.
- The installation must not corrupt any other existing plugins or hook registrations.
