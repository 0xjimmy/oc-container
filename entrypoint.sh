#!/usr/bin/env bash
set -euo pipefail

fix_permissions() {
    local fixed=0
    for dir in "$HOME/dev" "$HOME/.config/opencode" "$HOME/.ssh"; do
        if [[ -d "$dir" ]]; then
            if ! touch "$dir/.opencode_write_test" 2>/dev/null; then
                echo "[entrypoint] Fixing permissions for $dir"
                chown -R "$(id -u):$(id -g)" "$dir"
                fixed=1
            else
                rm -f "$dir/.opencode_write_test"
            fi
        fi
    done
    if [[ $fixed -eq 1 ]]; then
        echo "[entrypoint] Permissions fixed"
    fi
}

if [[ $(id -u) -eq 0 ]]; then
    fix_permissions
    export HOME="${HOME:-/home/opencode}"
    exec sudo -u opencode "$0" "$@"
fi

mkdir -p "$HOME/dev" "$HOME/.config/opencode" "$HOME/.ssh"

if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
  ssh-keygen -t ed25519 -f "$HOME/.ssh/id_ed25519" -N "" -C "${OPENCODE_SSH_KEY_COMMENT:-opencode@container}" >/dev/null
fi

if [[ -f "$HOME/.ssh/id_ed25519" && ! -f "$HOME/.ssh/id_ed25519.pub" ]]; then
  ssh-keygen -y -f "$HOME/.ssh/id_ed25519" >"$HOME/.ssh/id_ed25519.pub"
fi

chmod 700 "$HOME/.ssh" || true
chmod 600 "$HOME/.ssh/id_ed25519" 2>/dev/null || true
chmod 644 "$HOME/.ssh/id_ed25519.pub" 2>/dev/null || true

OPENCODE_HOSTNAME=${OPENCODE_HOSTNAME:-0.0.0.0}
OPENCODE_PORT=${OPENCODE_PORT:-4096}

if opencode --help 2>/dev/null | grep -q -- "--serve"; then
  exec opencode --serve --hostname "$OPENCODE_HOSTNAME" --port "$OPENCODE_PORT"
fi

exec opencode serve --hostname "$OPENCODE_HOSTNAME" --port "$OPENCODE_PORT"
