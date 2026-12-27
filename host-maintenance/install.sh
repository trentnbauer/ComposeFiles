#!/usr/bin/env bash
# Usage (as root): install.sh https://<portainer-server>:9443
set -euo pipefail
url=${1:?usage: install.sh https://<portainer-server>:9443}

mkdir -p /usr/local/sbin
echo "PORTAINER_URL=$url" > /etc/host-maintenance.env
cat > /usr/local/sbin/host-maintenance <<'RUNNER'
#!/usr/bin/env bash
set -euo pipefail
set -a; . /etc/host-maintenance.env; set +a
script=$(mktemp); trap 'rm -f "$script"' EXIT
curl -fsSL -m 60 https://raw.githubusercontent.com/trentnbauer/ComposeFiles/main/host-maintenance/run.sh -o "$script"
bash "$script"
RUNNER
chmod 755 /usr/local/sbin/host-maintenance

if [ -d /usr/syno ]; then
  # DSM has no systemd timers or crontab command; fields in /etc/crontab must be tab separated.
  if ! grep -q host-maintenance /etc/crontab; then
    printf '30\t0\t*\t*\t*\troot\t/usr/local/sbin/host-maintenance >/var/log/host-maintenance.log 2>&1\n' >> /etc/crontab
  fi
  /usr/syno/bin/synosystemctl restart crond
  exit 0
fi

cat > /etc/systemd/system/host-maintenance.service <<'UNIT'
[Unit]
Description=Daily host maintenance from ComposeFiles
After=network-online.target docker.service
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/host-maintenance
UNIT
cat > /etc/systemd/system/host-maintenance.timer <<'UNIT'
[Unit]
Description=Run host maintenance every 24 hours

[Timer]
OnCalendar=daily
RandomizedDelaySec=1h
Persistent=true

[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload
systemctl enable --now host-maintenance.timer
