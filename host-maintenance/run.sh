#!/usr/bin/env bash
# Fetched from main and run as root on every host, once a day.
# To add a task: write a function and add its name to the list in main().
set -euo pipefail
export PATH="$PATH:/usr/local/bin"   # docker on Synology

update_portainer_agent() {
  local c=portainer_edge_agent version image net envfile
  docker inspect "$c" >/dev/null 2>&1 || { echo "no $c here"; return 0; }
  if docker inspect "${c}_old" >/dev/null 2>&1; then
    echo "${c}_old exists from a failed run, sort it out by hand" >&2; return 1
  fi

  # Follow the server's version so the agent never gets ahead of it.
  version=$(curl -fsSk -m 20 "${PORTAINER_URL:?}/api/status" | sed -n 's/.*"Version":"\([0-9.]*\)".*/\1/p')
  [ -n "$version" ] || { echo "cannot read server version" >&2; return 1; }
  image="portainer/agent:$version"
  docker pull -q "$image" >/dev/null
  if [ "$(docker inspect -f '{{.Image}}' "$c")" = "$(docker image inspect -f '{{.Id}}' "$image")" ]; then
    echo "agent already on $version"; return 0
  fi

  local args=(-d --name "$c" --restart always)
  local bind
  while IFS= read -r bind; do
    if [ -n "$bind" ]; then args+=(-v "$bind"); fi
  done < <(docker inspect -f '{{range .HostConfig.Binds}}{{println .}}{{end}}' "$c")
  local opt
  while IFS= read -r opt; do
    if [ -n "$opt" ]; then args+=(--security-opt "$opt"); fi
  done < <(docker inspect -f '{{range .HostConfig.SecurityOpt}}{{println .}}{{end}}' "$c")
  net=$(docker inspect -f '{{.HostConfig.NetworkMode}}' "$c")
  if [ "$net" != default ] && [ "$net" != bridge ]; then args+=(--network "$net"); fi

  # env holds the edge key: keep it in a root-only file, not on the command line.
  envfile=$(umask 077; mktemp)
  docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$c" | grep -E '^(EDGE|AGENT)[A-Z_]*=' > "$envfile"

  docker stop "$c" >/dev/null
  docker rename "$c" "${c}_old"
  if docker run "${args[@]}" --env-file "$envfile" "$image" >/dev/null \
      && sleep "${SETTLE:-30}" \
      && [ "$(docker inspect -f '{{.State.Running}} {{.RestartCount}}' "$c")" = "true 0" ]; then
    rm -f "$envfile"
    docker rm "${c}_old" >/dev/null
    echo "agent updated to $version"
  else
    rm -f "$envfile"
    docker logs --tail 20 "$c" >&2 || true
    docker rm -f "$c" >/dev/null 2>&1 || true
    docker rename "${c}_old" "$c"
    docker start "$c" >/dev/null
    echo "update to $version failed, rolled back" >&2; return 1
  fi
}

main() {
  local task failed=0
  for task in update_portainer_agent; do
    echo "== $task"
    # separate shell so set -e still applies and one failure does not stop the rest
    bash "$0" "$task" || failed=1
  done
  return $failed
}

"${1:-main}"
