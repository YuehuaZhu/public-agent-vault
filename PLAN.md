# PLAN.md — public-agent-vault v2 架构蓝图

## 1. 目标与边界

将原本按工具物理双份拷贝的 `builder/claude` + `builder/codex` 架构，升级为 **单一真源（Single Source of Truth）+ 分层解耦** 的大一统 AI Agent 配置仓库，同时服务：
- 个人多端（本机 Mac + 云端 Linux 主机/容器，跨 Claude Code / Codex / Antigravity / Gemini CLI）；
- 公司团队赋能（平滑迁入内网 GitLab，支持各业务线以 MR 沉淀内部 Skill）。

## 2. 目录结构与模块边界

| 目录 / 文件 | 职责与边界 | 所有权 |
| :--- | :--- | :--- |
| `instructions/AGENTS.md` | 团队通用全局指令（Karpathy 四原则 + 工程红线 + 工具路由），**不含个人称呼或密钥** | 平台维护 |
| `instructions/personal.example.md` | 个人叠加层模板；本机 `~/.agents/personal.md` 由安装脚本自动拼接，仓库更新不覆盖个人偏好 | 员工个人本地 |
| `skills/` | 仓库内自研与路由 Skill（`lark-router` / `wecom-router` / `douyin-open-cli` / `repo-init` / `team-collab` / `office-kit-pptx`），符合 `agentskills.io` 规范 | 平台维护 |
| `domains/` | 公司各业务线内部 Skill 贡献区（按 `domains/<team>/<skill>/SKILL.md` 组织），由 `CODEOWNERS` 自治审核 | 各业务线 |
| `agents.toml` | 外部上游 Skill 声明（如 `obra/superpowers`），**不拷源码进仓库**，由 `install.sh` / `npx skills` 声明式拉取 | 平台维护 |
| `cli/tools.json` | 配套必装与可选 CLI 清单（`lark-cli`、`wecom-cli`、`douyin-open-cli`、`agent-reach`、`gh`、`glab`） | 平台维护 |
| `mcp/servers.example.json` | 通用 MCP 服务器声明模板（仅占位符，严禁填写真实密钥） | 平台维护 |
| `hooks/` | Claude Code & Codex 共享 Hook 扩展位（遵循 `stdin JSON / exit 0|2` 协议），默认留空按需启用 | 平台/按需 |
| `.claude-plugin/marketplace.json` | Claude Code 原生插件市场入口（支持 GitHub / 内网 GitLab 订阅） | 平台维护 |
| `scripts/` | `install.sh`（一键装机）、`refresh-routers.sh`（刷新飞书/企微双路由）、`validate.py`（CI 校验器） | 平台维护 |

## 3. 四层隔离红线

1. **公共层（本仓库）**：团队通用规则、自研 Skill、双办公大路由、CLI 清单、空模板。
2. **上游层（声明拉取）**：`obra/superpowers` 等高频迭代开源框架走 `npx skills` 拉取，不入库。
3. **个人层（绝不入库）**：个人称呼偏好（`~/.agents/personal.md`）、本机路径专属技能（如 `viewmind-context`）、任何 API Key / Token / Cookie。
4. **宿主层（只读隔离）**：Orca（`orca-*`）、Cindy（`cindy-*`）等宿主软件自动注入的 Skill 与 Hook，`install.sh` 绝不覆盖。

## 4. 演进路线

- [x] **v2.0**：单一真源架构落地，飞书/企微双大路由压降 56% 常驻 Token，补齐 `cli/`、`mcp/`、`hooks/`、`domains/` 与 CI 门禁。
- [ ] **v2.1**：`repo-init` 与 `team-collab` 补齐 GitLab（`glab` + MR + `.gitlab-ci.yml`）双平台支持。
- [ ] **v2.2**：迁入公司内网 GitLab，按业务线配置 `CODEOWNERS` 与自动化目录索引。
