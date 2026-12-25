# public-agent-vault (v2)

面向个人多端（Mac / 云主机 / 容器）与公司团队的 **单一真源 AI Agent 配置库**。一份仓库统管 **全局指令 + Skills（含飞书/企微大路由）+ 配套 CLI 清单 + MCP/Hook 扩展位**，无缝共享给 **Claude Code、Codex、Antigravity、Gemini CLI** 等多种 Harness。

> 旧版双份目录结构（`builder/claude` + `builder/codex`）已归档至 `v1-legacy` 标签。

---

## 目录结构

```text
public-agent-vault/
├── PLAN.md                         # 架构约定、模块边界与路线图
├── CODEOWNERS                      # 业务线自治审核配置（适配公司 GitLab）
├── agents.toml                     # 声明式外部依赖（如 obra/superpowers，不拷源码）
├── .claude-plugin/marketplace.json # Claude Code 原生插件市场入口
├── instructions/
│   ├── AGENTS.md                   # 公共全局指令（Karpathy 四原则 + 工程红线 + 路由）
│   └── personal.example.md         # 个人叠加层模板（放 ~/.agents/personal.md，不入库）
├── skills/                         # 单一真源 Skills（符合 agentskills.io 规范）
│   ├── lark-router/                # 飞书统一路由（内含最新 25 个官方模块）
│   ├── wecom-router/               # 企微统一路由（内含最新 15 个官方模块）
│   ├── douyin-open-cli/            # 抖音开放平台 Skill
│   ├── office-kit-pptx/            # 本地可编辑 PPTX 生成
│   ├── repo-init/                  # 新项目脚手架
│   └── team-collab/                # 团队 Issue/PR/发版协同工作流
├── domains/                        # 公司各业务线内部 Skill 贡献区（按团队目录自治）
├── cli/tools.json                  # 配套必装 & 可选 CLI 清单
├── mcp/servers.example.json        # 通用 MCP 声明模板（严禁放真实密钥）
├── hooks/                          # Claude Code & Codex 共享 Hook 扩展位（默认留空）
└── scripts/
    ├── install.sh                  # 一键装机（支持合并个人层、装上游、装 CLI、装部门域）
    ├── refresh-routers.sh          # 一键从上游拉取最新飞书/企微模块并校验路由完整
    └── validate.py                 # YAML / 路由死链 / 敏感信息扫描校验器
```

---

## 快速上手

### 1. 克隆并一键安装（本机 / 云主机 / 容器通用）

```bash
git clone https://github.com/YuehuaZhu/public-agent-vault.git
cd public-agent-vault

# 仅同步全局指令 + 仓库内 Skills（自动铺到 ~/.agents/skills 并软链 Claude Code）
./scripts/install.sh

# 完整装机：同时拉取上游 superpowers + 安装全部必装 CLI（lark-cli / wecom-cli / douyin-open-cli / agent-reach / gh）
./scripts/install.sh --with-upstream --with-cli
```

### 2. 保留你的个人偏好（不会被仓库更新覆盖）

```bash
cp instructions/personal.example.md ~/.agents/personal.md
# 按需编辑 ~/.agents/personal.md，之后每次运行 ./scripts/install.sh 会自动拼接在公共指令前
```

> 若本机装有 **Magpie**，`install.sh` 会自动调用 `magpie library instructions` 同步到 Claude Code & Codex；未装 Magpie（如云端容器或同事电脑）则自动使用标准软链，零依赖。

### 3. 日常维护与校验

```bash
# 刷新飞书/企微双路由到上游最新并自动检查路由表是否漏项
./scripts/refresh-routers.sh

# 本地校验（YAML 规范、路由死链、敏感信息/个人路径扫描）
python3 scripts/validate.py
```

### 4. 公司内网 GitLab 扩展（赋能团队）

- 各业务线按 `domains/<team>/<skill>/SKILL.md` 提交 MR，并在 `CODEOWNERS` 指定团队 Owner；
- 安装时按需订阅本部门技能：`./scripts/install.sh --domain <team>`；
- Claude Code 用户也可直接订阅私有插件市场：`/plugin marketplace add <gitlab-or-github-url>`。
