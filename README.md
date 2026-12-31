# ComposeFiles

The Docker Compose files I run in my homelab.

### 📖 [Read my guides at trentbauer.com/guides](https://www.trentbauer.com/guides)

The guides walk through setting these up, including the `.env` values. To see how it all fits together, have a look at [my homelab](https://www.trentbauer.com/homelab/homelab).

> [!WARNING]
> These are my **live** compose files, so they can change or break while I'm testing. I recommend copying what you need into your own repo and managing it from there.

## Stacks

### Media

| Stack | What it does | More info |
| --- | --- | --- |
| [plex](plex/docker-compose.yml) | Plex on an Nvidia GPU, with CrowdSec watching its log | [Guide](https://www.trentbauer.com/guides/installation-guides/plex) |
| [decluttarr](decluttarr/docker-compose.yml) | Removes stuck downloads from Radarr and Sonarr, then searches for new ones | [My setup](https://www.trentbauer.com/homelab/service-overviews/plex-suite/decluttar) |

### My apps

| Stack | What it does | More info |
| --- | --- | --- |
| [frames](frames/docker-compose.yml) | Turns your photos into collections of artwork | [GitHub](https://github.com/trentnbauer/frames) |
| [garage](garage/docker-compose.yml) | Tracks your cars, including service history, repairs and paperwork | [GitHub](https://github.com/trentnbauer/garage) |
| [ordarr](ordarr/docker-compose.yml) | Creates mixed-media collections in the order you want | [GitHub](https://github.com/trentnbauer/ordarr) |
| [trip](trip/docker-compose.yml) | Plans your road trips | [GitHub](https://github.com/trentnbauer/trip) |

### Security

| Stack | What it does | More info |
| --- | --- | --- |
| [crowdsec-web-ui](crowdsec-web-ui/docker-compose.yml) | Dashboard for your CrowdSec engines | [Guide](https://www.trentbauer.com/guides/installation-guides/crowdsec/web-ui) |
| [crowdsec-blocker](crowdsec-blocker/docker-compose.yml) | Blocks the addresses your CrowdSec engines ban, in the firewall of each Linux server you run it on | [CrowdSec docs](https://docs.crowdsec.net/u/bouncers/intro) |
| [crowdsec-unifi](crowdsec-unifi/docker-compose.yml) | CrowdSec for a UniFi gateway | [Guide](https://www.trentbauer.com/guides/installation-guides/crowdsec/unifi) |
| [honeypot](honeypot/docker-compose.yml) | Fake services that log and ban whoever connects. Run it on its own isolated host | [Guide](https://www.trentbauer.com/guides/installation-guides/honeypot) |
| [honeypot-dashboard](honeypot-dashboard/docker-compose.yml) | Shows the honeypot's logs in Grafana | [Guide](https://www.trentbauer.com/guides/installation-guides/honeypot) |
| [artex](artex/docker-compose.yml) | AI penetration tester. Only test systems you own or have permission to test | [GitHub](https://github.com/BaaRai/ARTEX) |

### Remote access and tools

| Stack | What it does | More info |
| --- | --- | --- |
| [kms](kms/docker-compose.yml) | KMS server, with a WireGuard VPN that only reaches the KMS server | [Guide](https://www.trentbauer.com/guides/installation-guides/kms) |
| [webssh](webssh/docker-compose.yml) | SSH and SFTP from your browser | [GitHub](https://github.com/bifrost0x/webssh) |
| [autoshift](autoshift/docker-compose.yml) | Redeems Gearbox SHiFT codes for you, for games like Borderlands | [Guide](https://www.trentbauer.com/guides/other-guides/gearbox-shift-codes) |

### Monitoring and maintenance

| Stack | What it does | More info |
| --- | --- | --- |
| [beszel](beszel/docker-compose.yml) | Server and Docker monitoring | [My setup](https://www.trentbauer.com/homelab/service-overviews/maintenance-and-monitoring/beszel) |
| [blackbox](blackbox/docker-compose.yml) | Timeline of what changed in your homelab, and when | [My setup](https://www.trentbauer.com/homelab/service-overviews/maintenance-and-monitoring/blackbox) |
| [autoheal](autoheal/docker-compose.yml) | Restarts unhealthy containers | [GitHub](https://github.com/willfarrell/docker-autoheal) |
| [prunemate](prunemate/docker-compose.yml) | Cleans up unused Docker images, containers, networks and volumes on a schedule | [My setup](https://www.trentbauer.com/homelab/service-overviews/maintenance-and-monitoring/prunemate) |
| [host-maintenance](host-maintenance) | Daily script that keeps my Portainer agents up to date. Not a compose stack | [Readme](host-maintenance/README.md) |

> [!CAUTION]
> `host-maintenance` downloads its script from this repo and runs it as root every day. Don't install it from here. Copy it to your own repo and change the address first.

## Using a stack

1. Copy the stack's folder into your own repo
2. Create a file called `.env` next to the `docker-compose.yml`, and fill in the values it needs. The guide lists them if there is one. Otherwise, look for `${...}` in the compose file and check the app's own docs
3. Deploy it with [Portainer](https://www.trentbauer.com/guides/installation-guides/portainer/deploy-your-first-gitops-stack), or run `docker compose up -d` in the folder

Keep your `.env` files out of public repos, as they hold your passwords.

## Good to know

- **Cloudflare:** labels starting with `dockflare.` or `dfgeneric.` publish a stack through a Cloudflare tunnel with [DockFlare](https://www.trentbauer.com/guides/other-guides/cloudflare/dockflare-tunnel-management). They do nothing if you don't run DockFlare
- **Ports:** `frames` and `garage` use the same CrowdSec ports (18080 and 16060). Change one if you run both on the same host
- **CrowdSec blocking:** an engine only decides who to ban. Set the same `CROWDSEC_BOUNCER_KEY` in its `.env` and in `crowdsec-blocker` to have those bans enforced
- **Updates:** images are pinned to a version and digest, so a stack only updates when its compose file changes. See [Container Updates](https://www.trentbauer.com/guides/installation-guides/gitops/managing-your-production-compose-files)
- **Do it yourself:** [Share your compose files](https://www.trentbauer.com/guides/installation-guides/gitops/share-your-compose-files) explains how I keep this repo public and my `.env` files private

## Need a hand?

Check the troubleshooting pages for [Portainer](https://www.trentbauer.com/guides/troubleshooting/portainer) and [Pterodactyl / Pelican](https://www.trentbauer.com/guides/troubleshooting/pterodactyl-pelican), or see [Support](https://www.trentbauer.com/guides/get-in-touch/support).
