# domains/ — 公司各业务线 Skill 贡献区

用于沉淀各部门/业务线的专属 AI Skill，与平台核心 `skills/` 物理隔离、按部门自治维护。

## 目录规范

```text
domains/
└── <team-slug>/
    └── <skill-name>/
        ├── SKILL.md          # 必填：含 name / description frontmatter，正文建议 ≤ 500 行
        ├── references/       # 可选：按需加载的参考文档
        └── scripts/          # 可选：可执行脚本（严禁硬编码密钥/Cookie/个人本机路径）
```

## 提交流程

1. 按规范新增 Skill 并更新仓库根 `CODEOWNERS` 中对应团队的审批人；
2. 本地运行 `python3 scripts/validate.py` 确保 YAML、链接与敏感信息扫描全部通过；
3. 提 PR / MR，由对应团队 Owner 审核合并后自动分发。
