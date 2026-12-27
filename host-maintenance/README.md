# host-maintenance

`run.sh` is fetched from `main` and run as root on each host every 24 hours.
**Anything merged here runs as root on every host**, so review changes before merging.

- Install on a host: `./install.sh https://<portainer-server>:9443`
- Run now: `host-maintenance`
- Logs: `journalctl -u host-maintenance` (Synology: `/var/log/host-maintenance.log`)
- A DSM update can reset `/etc/crontab` on Synology: rerun `install.sh` if the job disappears.
- Add a task: write a function in `run.sh`, add its name to the list in `main()`.

Current tasks: keep the Portainer edge agent on the same version as the server.

This repo is public: no secrets in these files.
