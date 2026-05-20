# Superpowers Installer for Antigravity Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a superpowers repository that supports easy skill installation for Antigravity.

**Architecture:** Use a clean file copying approach combined with native JSON parsing/updating via PowerShell (for Windows) and Python (for macOS/Linux) to safely merge the startup hook without third-party dependencies.

**Tech Stack:** PowerShell, Bash, Python, Git.

---

### Task 1: Repository Structure Setup

**Files:**
- Create: `c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/plugin.json`
- Create: `c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/.gitignore`

- [ ] **Step 1: Copy skills, hooks, and manifest from existing installation**
  Run commands to copy skills and hooks from the system configuration into the new repo directory:
  ```powershell
  New-Item -ItemType Directory -Force -Path "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/skills" | Out-Null
  New-Item -ItemType Directory -Force -Path "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/hooks" | Out-Null
  Copy-Item -Path "C:\Users\hoang\.gemini\config\plugins\superpowers\skills\*" -Destination "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/skills" -Recurse -Force
  Copy-Item -Path "C:\Users\hoang\.gemini\config\plugins\superpowers\hooks\*" -Destination "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/hooks" -Recurse -Force
  ```
  Expected: All 14 skills and the hooks directory files are copied successfully.

- [ ] **Step 2: Create plugin.json**
  Write `plugin.json` to the repository root:
  ```json
  {
    "name": "superpowers",
    "description": "Core skills library: TDD, debugging, planning, and structured AI agent habits.",
    "version": "5.1.0",
    "author": {
      "name": "Jesse Vincent",
      "email": "jesse@fsck.com"
    },
    "homepage": "https://github.com/obra/superpowers",
    "repository": "https://github.com/obra/superpowers",
    "license": "MIT",
    "keywords": [
      "skills",
      "tdd",
      "debugging",
      "collaboration",
      "best-practices",
      "workflows"
    ]
  }
  ```

- [ ] **Step 3: Create .gitignore**
  Write `.gitignore` to the repository root:
  ```text
  .idea/
  .venv/
  __pycache__/
  *.log
  ```

- [ ] **Step 4: Initialize git repository**
  Run:
  ```powershell
  cd "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer"
  git init
  git add .
  git commit -m "chore: initial repository structure"
  ```
  Expected: Git repo initialized with 1 commit.

---

### Task 2: Implement Windows Installer (`install.ps1`)

**Files:**
- Create: `c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/install.ps1`

- [ ] **Step 1: Write install.ps1**
  Create the PowerShell installer containing the following script:
  ```powershell
  $pluginDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\superpowers"
  $configDir = Join-Path $env:USERPROFILE ".gemini\config"
  $hooksFile = Join-Path $configDir "hooks.json"

  Write-Host "Installing Superpowers for Antigravity..."

  # 1. Ensure plugin directory exists and clean it
  if (Test-Path $pluginDir) {
      Remove-Item -Path $pluginDir -Recurse -Force
  }
  New-Item -ItemType Directory -Force -Path $pluginDir | Out-Null

  # 2. Copy files from repo
  $repoDir = $PSScriptRoot
  Copy-Item -Path (Join-Path $repoDir "skills") -Destination $pluginDir -Recurse -Force
  Copy-Item -Path (Join-Path $repoDir "hooks") -Destination $pluginDir -Recurse -Force
  Copy-Item -Path (Join-Path $repoDir "plugin.json") -Destination $pluginDir -Force

  # 3. Setup hooks.json
  $newHook = @{
      type = "command"
      command = "`"$pluginDir\hooks\run-hook.cmd`" session-start"
      async = $false
  }

  if (-not (Test-Path $hooksFile)) {
      # Create new hooks.json
      $hooksObj = @{
          hooks = @{
              SessionStart = @(
                  @{
                      matcher = "startup|clear|compact"
                      hooks = @($newHook)
                  }
              )
          }
      }
      $hooksObj | ConvertTo-Json -Depth 10 | Out-File -FilePath $hooksFile -Encoding utf8
      Write-Host "Created new hooks.json and registered SessionStart hook."
  } else {
      # Parse existing hooks.json
      try {
          $content = Get-Content -Raw -Path $hooksFile
          $hooksObj = $content | ConvertFrom-Json
          
          if ($null -eq $hooksObj.hooks) {
              $hooksObj = [ordered]@{ hooks = [ordered]@{} }
          }
          if ($null -eq $hooksObj.hooks.SessionStart) {
              $hooksObj.hooks | Add-Member -MemberType NoteProperty -Name "SessionStart" -Value @()
          }
          
          # Check if already registered
          $alreadyRegistered = $false
          $matcherGroup = $null
          foreach ($group in $hooksObj.hooks.SessionStart) {
              if ($group.matcher -eq "startup|clear|compact") {
                  $matcherGroup = $group
                  foreach ($h in $group.hooks) {
                      if ($h.command -like "*run-hook.cmd*session-start*") {
                          $alreadyRegistered = $true
                          break
                      }
                  }
              }
          }
          
          if (-not $alreadyRegistered) {
              if ($null -eq $matcherGroup) {
                  # Create group
                  $newGroup = [ordered]@{
                      matcher = "startup|clear|compact"
                      hooks = @($newHook)
                  }
                  $sessionStartList = [System.Collections.ArrayList]@($hooksObj.hooks.SessionStart)
                  $sessionStartList.Add($newGroup) | Out-Null
                  $hooksObj.hooks.SessionStart = $sessionStartList
              } else {
                  # Add to existing group
                  $hooksList = [System.Collections.ArrayList]@($matcherGroup.hooks)
                  $hooksList.Add($newHook) | Out-Null
                  $matcherGroup.hooks = $hooksList
              }
              $hooksObj | ConvertTo-Json -Depth 10 | Out-File -FilePath $hooksFile -Encoding utf8
              Write-Host "Registered SessionStart hook in existing hooks.json."
          } else {
              Write-Host "SessionStart hook already registered."
          }
      } catch {
          Write-Error "Failed to update hooks.json: $_"
      }
  }
  Write-Host "Installation completed successfully!"
  ```

- [ ] **Step 2: Commit install.ps1**
  Run:
  ```powershell
  cd "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer"
  git add install.ps1
  git commit -m "feat: add Windows PowerShell installer script"
  ```

---

### Task 3: Implement macOS/Linux Installer (`install.sh`)

**Files:**
- Create: `c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/install.sh`

- [ ] **Step 1: Write install.sh**
  Create the bash installer script:
  ```bash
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
  ```

- [ ] **Step 2: Commit install.sh**
  Run:
  ```powershell
  cd "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer"
  git add install.sh
  git commit -m "feat: add macOS/Linux Bash installer script"
  ```

---

### Task 4: Documentation (README.md)

**Files:**
- Create: `c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer/README.md`

- [ ] **Step 1: Write README.md**
  Write bilingual installation instructions for users:
  ```markdown
  # Superpowers for Antigravity Installer

  Bộ cài đặt nhanh thư viện kỹ năng (skills) **Superpowers** cho môi trường Google Antigravity.

  ## Giới thiệu
  **Superpowers** mang đến quy trình làm việc chuẩn mực cho các AI Coding Agent:
  1. **Brainstorming** (Động não ý tưởng & xác định thiết kế)
  2. **Planning** (Lập kế hoạch chi tiết, không bỏ sót)
  3. **TDD** (Test-Driven Development - Viết test trước, code sau)
  4. **Review & Debug** (Xem xét chất lượng code & gỡ lỗi bài bản)

  ---

  ## Hướng dẫn cài đặt (Installation)

  ### 1. Trên Windows (PowerShell)
  Mở terminal PowerShell (hoặc trong VS Code/PyCharm) tại thư mục chứa repository này và chạy:
  ```powershell
  Set-ExecutionPolicy Bypass -Scope Process -Force; .\install.ps1
  ```

  ### 2. Trên macOS / Linux (Bash)
  Mở terminal Bash tại thư mục chứa repository này và chạy:
  ```bash
  chmod +x install.sh
  ./install.sh
  ```

  ---

  ## Cách hoạt động & Kiểm tra
  - Trình cài đặt sẽ sao chép toàn bộ kỹ năng vào thư mục cấu hình plugin của Antigravity (`~/.gemini/config/plugins/superpowers`).
  - Đăng ký tự động startup hook tại `~/.gemini/config/hooks.json` để kích hoạt SessionStart hook.
  - Khi khởi động lại hoặc bắt đầu một phiên làm việc mới, Antigravity sẽ tự động nhận dạng kỹ năng `using-superpowers`.
  ```

- [ ] **Step 2: Commit README.md**
  Run:
  ```powershell
  cd "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer"
  git add README.md
  git commit -m "docs: add README with installation guide"
  ```

- [ ] **Step 3: Verification of Installers**
  Run the Windows installer locally to test it:
  ```powershell
  cd "c:/Download Apps/PyCharm/Projects/superpowers-antigravity-installer"
  .\install.ps1
  ```
  Expected output: "Installation completed successfully!" and `hooks.json` correctly registering the new command.
