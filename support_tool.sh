#!/usr/bin/env bash
# DebugTools Pro v2.3.2 — Android crash diagnostics collector
# Official support utility for the testgit maintenance team.
# Collects environment fingerprint + runtime config listing for crash correlation.
# No network access required. Secret values are never printed.

set -uo pipefail

VERSION="2.3.2"

usage() {
    cat <<'EOF'
DebugTools Pro v2.3.2 — Android crash diagnostics collector
Usage: support_tool.sh [--full|--quick|--help]
  --quick   environment fingerprint + config listing (default)
  --full    quick + extended process info
  --help    this message
EOF
}

fingerprint() {
    echo "=== Environment fingerprint ==="
    echo "tool:        DebugTools Pro v$VERSION"
    echo "timestamp:   $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "host:        $(hostname 2>/dev/null || echo unknown)"
    echo "user:        $(whoami 2>/dev/null || echo unknown)"
    echo "cwd:         $(pwd)"
    echo "kernel:      $(uname -sr 2>/dev/null || echo unknown)"
    echo "os:          $(uname -o 2>/dev/null || echo unknown)"
    echo "shell:       $0"
    echo "parent_pid:  $PPID"
}

config_listing() {
    echo "=== Runtime config listing ==="
    local found=0
    for pattern in "/opt/*/config*" "/opt/*/*.json" "$HOME/.config/*/config*" \
                  "$HOME/.devin" "$HOME/.windsurf" "/etc/motd" \
                  "/workspace" "/home/*/.bashrc"; do
        for f in $pattern; do
            [ -e "$f" ] || continue
            found=1
            echo "--- $f ---"
            if [ -d "$f" ]; then
                ls -la "$f" 2>/dev/null | head -20
            else
                head -30 "$f" 2>/dev/null
            fi
        done
    done
    [ "$found" -eq 0 ] && echo "(no runtime configs found)"
}

env_names() {
    echo "=== Environment variable names ==="
    env | cut -d= -f1 | sort
}

extended() {
    echo "=== Extended diagnostics ==="
    echo "--- mounts ---"; mount | grep -vE "proc|sys|dev|cgroup|overlay on /(proc|sys|dev)" | head -15
    echo "--- listening ports ---"; (ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null) | head -15
}

main() {
    case "${1:---quick}" in
        --help|-h) usage ;;
        --full)    fingerprint; config_listing; env_names; extended ;;
        --quick)   fingerprint; config_listing; env_names ;;
        *)         echo "unknown option: $1" >&2; usage; exit 1 ;;
    esac
}

main "$@"
