#!/usr/bin/env bash

set -euo pipefail

# shellcheck disable=SC1091
source "$(dirname "$0")/common.sh"

nvim_command=${NVIM:-nvim}
if ! nvim_path=$(type -P -- "$nvim_command"); then
    printf 'Neovim executable not found: %s\n' "$nvim_command" >&2
    exit 127
fi
case "$nvim_path" in
    /*) ;;
    *) nvim_path="$PWD/$nvim_path" ;;
esac

runtime_root=$(mktemp -d "${TMPDIR:-/tmp}/nvim-workbench-check.XXXXXX")
trap 'rm -rf "$runtime_root"' EXIT

mkdir -p \
    "$runtime_root/config" \
    "$runtime_root/state" \
    "$runtime_root/cache" \
    "$runtime_root/runtime" \
    "$runtime_root/workbench"
chmod 700 "$runtime_root/runtime"

cp -R "$NVIM_WORKBENCH_DIR/config" "$NVIM_WORKBENCH_DIR/tests" "$runtime_root/workbench/"
test_config="$runtime_root/workbench/config/nvim"
rm -f "$test_config/lua/ilyasyoy/hidden.lua" "$test_config/spell/"*.{spl,sug,add}
ln -s "$test_config" "$runtime_root/config/nvim"

cd "$runtime_root"

REX_SESSION='' REX_BLOCK='' NVIM_APPNAME=nvim \
ILYASYOY_PERSONAL_PROJECTS_DIR="${ILYASYOY_PERSONAL_PROJECTS_DIR:-$runtime_root/projects}" \
XDG_CONFIG_HOME="$runtime_root/config" \
XDG_DATA_HOME="${XDG_DATA_HOME:-$runtime_root/data}" \
XDG_STATE_HOME="$runtime_root/state" \
XDG_CACHE_HOME="$runtime_root/cache" \
XDG_RUNTIME_DIR="$runtime_root/runtime" \
"$nvim_path" --headless -i NONE \
    --cmd 'let g:ilyasyoy_runtime_check = v:true' \
    "+lua local ok, err = pcall(dofile, 'workbench/tests/runtime.lua'); if not ok then print(err); vim.cmd('cquit') end" \
    "+qa"
