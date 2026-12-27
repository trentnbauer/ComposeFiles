#!/usr/bin/env bash
# Self-check with fake docker/curl: bash host-maintenance/test.sh
set -euo pipefail
dir=$(mktemp -d); trap 'rm -rf "$dir"' EXIT
cat > "$dir/docker" <<'FAKE'
#!/usr/bin/env bash
echo "$*" >> "$LOG"
case "$*" in
  "inspect portainer_edge_agent_old") exit 1 ;;
  *"{{.Image}}"*) echo "$CURRENT" ;;
  "image inspect"*) echo new ;;
  *Binds*) printf '/a:/b\n/:/host\n\n' ;;
  *SecurityOpt*) printf 'apparmor=unconfined\n\n' ;;
  *NetworkMode*) echo bridge ;;
  *Config.Env*) printf 'EDGE=1\nEDGE_KEY=k\nPATH=/x\n' ;;
  *State.Running*) echo "$STATE" ;;
esac
FAKE
echo 'echo "{\"Version\":\"2.45.6\"}"' | sed '1i#!/bin/sh' > "$dir/curl"
chmod +x "$dir"/*
run() { : > "$dir/log"; env PATH="$dir:$PATH" LOG="$dir/log" CURRENT="$1" STATE="$2" SETTLE=0 PORTAINER_URL=x bash "$(dirname "$0")/run.sh"; }
has() { grep -qF -- "$1" "$dir/log"; }

run new "true 0"; if has "stop portainer_edge_agent"; then exit 1; fi
run old "true 0"; has "-v /a:/b -v /:/host --security-opt apparmor=unconfined --env-file"; has "portainer/agent:2.45.6"; has "rm portainer_edge_agent_old"
if run old "false 0"; then exit 1; fi; has "rename portainer_edge_agent_old portainer_edge_agent"; has "start portainer_edge_agent"
echo OK
