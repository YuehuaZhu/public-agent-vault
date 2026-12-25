#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_DIR="${HOME}/.agents"
AGENTS_SKILLS="${AGENTS_DIR}/skills"
CLAUDE_DIR="${HOME}/.claude"
CLAUDE_SKILLS="${CLAUDE_DIR}/skills"
CODEX_DIR="${HOME}/.codex"
GEMINI_DIR="${HOME}/.gemini"

DRY_RUN=0
WITH_CLI=0
WITH_UPSTREAM=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --with-upstream     同时拉取上游 obra/superpowers（15 个研发方法论 Skill）
  --with-cli          检查并安装 tools.json 里的必装 CLI（飞书/企微/抖音/agent-reach/gh）
  --dry-run           仅预览，不修改本机文件
  -h, --help          显示帮助
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --with-cli) WITH_CLI=1; shift ;;
    --with-upstream) WITH_UPSTREAM=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

echo "==> 1. 同步全局指令 (.agents/AGENTS.md -> ~/.agents/AGENTS.md)"
run mkdir -p "$AGENTS_DIR" "$AGENTS_SKILLS" "$CLAUDE_DIR" "$CLAUDE_SKILLS" "$CODEX_DIR" "$GEMINI_DIR"

MERGED_INST="${AGENTS_DIR}/AGENTS.md"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] render ${MERGED_INST} from .agents/AGENTS.md (+ ~/.agents/personal.md if present)"
else
  TMP_INST="$(mktemp)"
  if [[ -f "${AGENTS_DIR}/personal.md" ]]; then
    cat "${AGENTS_DIR}/personal.md" > "$TMP_INST"
    printf '\n\n' >> "$TMP_INST"
  fi
  cat "${REPO_ROOT}/.agents/AGENTS.md" >> "$TMP_INST"
  mv "$TMP_INST" "$MERGED_INST"

  MAGPIE_BIN="/Applications/magpie.app/Contents/MacOS/magpie"
  if [[ -x "$MAGPIE_BIN" ]]; then
    "$MAGPIE_BIN" library instructions set "$MERGED_INST"
    "$MAGPIE_BIN" library instructions agents claude,codex
    "$MAGPIE_BIN" library sync
  else
    ln -sfn "../.agents/AGENTS.md" "${CLAUDE_DIR}/CLAUDE.md"
    ln -sfn "../.agents/AGENTS.md" "${CODEX_DIR}/AGENTS.md"
  fi
  ln -sfn "../.agents/AGENTS.md" "${GEMINI_DIR}/GEMINI.md"
fi

echo "==> 2. 同步 Skills (.agents/skills/* -> ~/.agents/skills/ 并软链给 Claude Code)"
for src in "${REPO_ROOT}/.agents/skills"/*; do
  [[ -d "$src" && -f "${src}/SKILL.md" ]] || continue
  name="$(basename "$src")"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] sync ${name} -> ${AGENTS_SKILLS}/${name} & symlink ${CLAUDE_SKILLS}/${name}"
  else
    rm -rf "${AGENTS_SKILLS:?}/${name}"
    cp -R "$src" "${AGENTS_SKILLS}/${name}"
    rm -rf "${CLAUDE_SKILLS:?}/${name}"
    ln -s "../../.agents/skills/${name}" "${CLAUDE_SKILLS}/${name}"
  fi
done

if [[ "$WITH_UPSTREAM" -eq 1 ]]; then
  echo "==> 3. 拉取上游研发套件 (obra/superpowers)"
  run npx -y skills add obra/superpowers -g -a claude-code -a codex -y
fi

if [[ "$WITH_CLI" -eq 1 ]]; then
  echo "==> 4. 检查并安装必装 CLI (tools.json)"
  python3 - "$REPO_ROOT/tools.json" "$DRY_RUN" <<'PY'
import json, subprocess, sys
from pathlib import Path

cfg = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
dry = sys.argv[2] == "1"

for tool in cfg.get("required", []):
    name = tool["name"]
    chk = subprocess.run(tool["check"], shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if chk.returncode == 0:
        print(f"  [OK] {name} already installed")
        continue
    cmd = tool["install"]
    if dry:
        print(f"  [dry-run] install {name}: {cmd}")
    else:
        print(f"  [INSTALL] {name}: {cmd}")
        subprocess.run(cmd, shell=True, check=True)
PY
fi

echo "完成！宿主自带 skill（如 orca-* / cindy-*）与你的个人 skill 未受影响。"
