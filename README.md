# Superpowers for Antigravity Installer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> **Description:** One-click installer and configuration wrapper to equip Google Antigravity with Superpowers agentic skills (TDD, Systematic Debugging, Planning, Brainstorming).
>
> *Bộ cài đặt tự động và tích hợp thư viện kỹ năng Superpowers vào môi trường Google Antigravity IDE chỉ với 1 click.*

## Giới thiệu
**Superpowers** mang đến quy trình làm việc chuẩn mực cho các AI Coding Agent:
1. **Brainstorming** (Động não ý tưởng & xác định thiết kế)
2. **Planning** (Lập kế hoạch chi tiết, không bỏ sót)
3. **TDD** (Test-Driven Development - Viết test trước, code sau)
4. **Review & Debug** (Xem xét chất lượng code & gỡ lỗi bài bản)

---

## Hướng dẫn cài đặt (Installation)

### 1. Trên Windows (PowerShell)
Mở terminal PowerShell tại thư mục chứa repository này và chạy lệnh:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; .\install.ps1
```

### 2. Trên macOS / Linux (Bash)
Mở terminal Bash tại thư mục chứa repository này và chạy lệnh:
```bash
chmod +x install.sh
./install.sh
```

---

## Cách hoạt động & Kiểm tra
- Trình cài đặt sẽ sao chép toàn bộ kỹ năng vào thư mục cấu hình plugin của Antigravity (`~/.gemini/config/plugins/superpowers`).
- Đăng ký tự động startup hook tại `~/.gemini/config/hooks.json` để kích hoạt SessionStart hook.
- Khi khởi động lại hoặc bắt đầu một phiên làm việc mới, Antigravity sẽ tự động nhận dạng các kỹ năng (như `using-superpowers`, `brainstorming`, `test-driven-development`,...).
