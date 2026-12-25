# Hooks 扩展位（Claude Code & Codex 共享）

本目录默认留空（极简优先，不预装多余拦截或重复弹窗脚本）。

## 共享协议

Claude Code（`~/.claude/settings.json`）与 Codex（`~/.codex/hooks.json`）均已支持同构生命周期事件（`SessionStart` / `UserPromptSubmit` / `PreToolUse` / `PostToolUse` / `Stop`）及脚本协议：
- **输入**：`stdin` 传入事件 JSON；
- **输出**：`exit 0` 放行；`exit 2` 阻断并把 `stderr` 原因反馈给模型。

## 如何扩展

1. 将可复用脚本放进本目录（如 `hooks/guard-secrets.sh`），并确保可执行（`chmod +x`）；
2. **禁止**在公共 Hook 中写入密钥或覆盖宿主软件（如 Orca / `claude-notifications`）自带的 Hook 条目；
3. 按需注册进本机 `~/.claude/settings.json` 与 `~/.codex/hooks.json`。
