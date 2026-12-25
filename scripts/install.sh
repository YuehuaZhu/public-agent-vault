#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AGENTS_DIR="${HOME}/.agents"
AGENTS_SKILLS="${AGENTS_DIR}/skills"
CLAUDE_DIR="${HOME}/.claude"
CLAUDE_SKILLS="${CLAUDE_DIR}/skills"
CODEX_DIR="${HOME}/.codex"
GEMINI_DIR="${HOME}/.gemini"

DRY_RUN=0
WITH_CLI=0
WITH_UPSTREAM=0
DOMAINS=()

usage() {
  cat <<'EOF'
Usage: ./scripts/install.sh [options]

Options:
  --with-upstream     Install declarative upstream skills from agents.toml (e.g. obra/superpowers)
  --with-cli          Install missing required CLIs declared in cli/tools.json
  --domain <team>     Also install skills from domains/<team>/* (repeatable)
  --dry-run           Preview actions without modifying files
  -h, --help          Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --with-cli) WITH_CLI=1; shift ;;
    --with-upstream) WITH_UPSTREAM=1; shift ;;
    --domain) DOMAINS+=("$2"); shift 2 ;;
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

echo "==> 1. Sync global instructions (public + optional ~/.agents/personal.md)"
run mkdir -p "$AGENTS_DIR" "$AGENTS_SKILLS" "$CLAUDE_DIR" "$CLAUDE_SKILLS" "$CODEX_DIR" "$GEMINI_DIR"

MERGED_INST="${AGENTS_DIR}/AGENTS.md"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] render ${MERGED_INST} from instructions/AGENTS.md (+ ~/.agents/personal.md if present)"
else
  TMP_INST="$(mktemp)"
  if [[ -f "${AGENTS_DIR}/personal.md" ]]; then
    cat "${AGENTS_DIR}/personal.md" > "$TMP_INST"
    printf '\n\n' >> "$TMP_INST"
  fi
  cat "${REPO_ROOT}/instructions/AGENTS.md" >> "$TMP_INST"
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

echo "==> 2. Install repo skills into ~/.agents/skills and symlink to ~/.claude/skills"
install_skill_dir() {
  local src="$1"
  local name
  name="$(basename "$src")"
  [[ -f "${src}/SKILL.md" ]] || return 0
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] sync skill ${name} -> ${AGENTS_SKILLS}/${name} & symlink ${CLAUDE_SKILLS}/${name}"
  else
    rm -rf "${AGENTS_SKILLS:?}/${name}"
    cp -R "$src" "${AGENTS_SKILLS}/${name}"
    rm -rf "${CLAUDE_SKILLS:?}/${name}"
    ln -s "../../.agents/skills/${name}" "${CLAUDE_SKILLS}/${name}"
  fi
}

for d in "${REPO_ROOT}/skills"/*; do
  [[ -d "$d" ]] && install_skill_dir "$d"
done

if [[ ${#DOMAINS[@]} -gt 0 ]]; then
  for team in "${DOMAINS[@]}"; do
    if [[ -d "${REPO_ROOT}/domains/${team}" ]]; then
      for d in "${REPO_ROOT}/domains/${team}"/*; do
        [[ -d "$d" ]] && install_skill_dir "$d"
      done
    else
      echo "Warning: domain not found: domains/${team}" >&2
    fi
  done
fi

if [[ "$WITH_UPSTREAM" -eq 1 ]]; then
  echo "==> 3. Install declarative upstream skills (obra/superpowers)"
  run npx -y skills add obra/superpowers -g -a claude-code -a codex -y
fi

if [[ "$WITH_CLI" -eq 1 ]]; then
  echo "==> 4. Check & install required CLIs from cli/tools.json"
  python3 - "$REPO_ROOT/cli/tools.json" "$DRY_RUN" <<'PY'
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

echo "Done! Note: host-managed skills (orca-*, cindy-*) and personal skills were left untouched."
