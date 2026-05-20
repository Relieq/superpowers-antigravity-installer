# Superpowers for Antigravity Installer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A one-click installer and configuration wrapper to equip the Google Antigravity AI coding agent with the **Superpowers** skill library (TDD, Systematic Debugging, Planning, Brainstorming).

## About Superpowers
**Superpowers** is a software development methodology and agentic skills framework designed to bring engineering discipline to AI coding agents:
1. **Brainstorming**: Explore requirements, design parameters, and align with the user before writing any code.
2. **Planning**: Create detailed, step-by-step implementation plans containing exact files and verification commands.
3. **Test-Driven Development (TDD)**: Always write failing tests first (Red), implement minimum code to pass (Green), and refactor.
4. **Code Review & Systematic Debugging**: Enforce strict validation gates and locate/fix issues systematically.

---

## Installation

### 1. Windows (PowerShell)
Open your PowerShell terminal in the cloned repository directory and execute the following command:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; .\install.ps1
```

### 2. macOS / Linux (Bash)
Open your terminal in the cloned repository directory and run:
```bash
chmod +x install.sh
./install.sh
```

---

## How It Works
- The installer automatically creates the plugin folder structure at `~/.gemini/config/plugins/superpowers`.
- It safely parses and registers the `SessionStart` hook inside `~/.gemini/config/hooks.json` to bootstrap the skills during agent initialization.
- Upon starting a new session, the Antigravity agent will recognize and inherit the superpowers skills.

---

## Giới thiệu (Vietnamese Quick Start)
Bộ cài đặt tự động một click cho thư viện kỹ năng **Superpowers** trên môi trường Google Antigravity.

- **Windows**: Chạy lệnh PowerShell trên tại thư mục dự án để cài đặt tự động.
- **macOS / Linux**: Chạy lệnh Bash tương ứng.
Trình cài đặt sẽ tự động sao chép các kỹ năng vào thư mục plugins của Gemini (`~/.gemini/config/plugins/superpowers`) và tự động cấu hình startup hook trong `hooks.json`.
