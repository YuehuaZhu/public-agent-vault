#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "==> Fetching latest larksuite/cli skills..."
git clone --depth 1 --filter=blob:none --sparse https://github.com/larksuite/cli.git "${TMP_DIR}/lark-cli"
git -C "${TMP_DIR}/lark-cli" sparse-checkout set skills

rm -rf "${REPO_ROOT}/skills/lark-router"/lark-*
for d in "${TMP_DIR}/lark-cli/skills"/lark-*; do
  [[ -d "$d" ]] && cp -R "$d" "${REPO_ROOT}/skills/lark-router/"
done

echo "==> Fetching latest WeComTeam/wecom-cli skills..."
git clone --depth 1 --filter=blob:none --sparse https://github.com/WeComTeam/wecom-cli.git "${TMP_DIR}/wecom-cli"
git -C "${TMP_DIR}/wecom-cli" sparse-checkout set skills

rm -rf "${REPO_ROOT}/skills/wecom-router"/wecomcli-*
for d in "${TMP_DIR}/wecom-cli/skills"/wecomcli-*; do
  [[ -d "$d" ]] && cp -R "$d" "${REPO_ROOT}/skills/wecom-router/"
done

echo "==> Running validation (checks for newly added unindexed modules)..."
python3 "${REPO_ROOT}/scripts/validate.py"
