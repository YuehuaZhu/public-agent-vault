#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "==> 拉取最新 larksuite/cli 技能..."
git clone --depth 1 --filter=blob:none --sparse https://github.com/larksuite/cli.git "${TMP_DIR}/lark-cli"
git -C "${TMP_DIR}/lark-cli" sparse-checkout set skills

rm -rf "${REPO_ROOT}/.agents/skills/lark-router"/lark-*
for d in "${TMP_DIR}/lark-cli/skills"/lark-*; do
  [[ -d "$d" ]] && cp -R "$d" "${REPO_ROOT}/.agents/skills/lark-router/"
done

echo "==> 拉取最新 WeComTeam/wecom-cli 技能..."
git clone --depth 1 --filter=blob:none --sparse https://github.com/WeComTeam/wecom-cli.git "${TMP_DIR}/wecom-cli"
git -C "${TMP_DIR}/wecom-cli" sparse-checkout set skills

rm -rf "${REPO_ROOT}/.agents/skills/wecom-router"/wecomcli-*
for d in "${TMP_DIR}/wecom-cli/skills"/wecomcli-*; do
  [[ -d "$d" ]] && cp -R "$d" "${REPO_ROOT}/.agents/skills/wecom-router/"
done

echo "==> 运行校验（检查是否有新增模块未登记进路由表）..."
python3 "${REPO_ROOT}/scripts/validate.py"
