# Homelab: you talk to Hermes, Claude Code writes, GitHub tests, Dokploy hosts

**Your setup:** a brand new PC with NixOS, 32 GB RAM and 1 TB disk, which is plenty. Your "yes" in chat is enough to deploy. Some apps are public through your Cloudflare domain; others are private and used only by your other apps. The Dokploy panel stays private on Tailscale.

## The flow
1. You message Hermes: "add login to myapp".
2. Hermes runs Claude Code in that repo, checks the result, then commits and pushes to `main`.
3. The GitHub runner on your PC runs the tests. The result shows on the commit in GitHub.
4. Hermes reports back: "abc123 is green, deploy?"
5. You say yes. Hermes moves the `production` branch to that exact commit.
6. That push starts `deploy.yml` on your runner. It checks the commit passed CI, then tells Dokploy to deploy.
7. The workflow waits for Dokploy, confirms it deployed that exact commit, then checks the app's health URL. GitHub shows whether the deploy worked.

**Why a `production` branch:** Dokploy's documented API deploys a configured branch, not a chosen commit. The branch pins exactly what you approved.

## Software
- **Tailscale**: private access to the PC and the Dokploy panel.
- **Docker + Dokploy**: Dokploy brings Traefik, which routes each domain to the right service.
- **GitHub Actions runner**: `services.github-runners` in NixOS.
- **Hermes**: official Docker image, using an open model through OpenRouter.
- **Claude Code and `gh`**: installed inside the Hermes container, in its persistent home (`/opt/data/home`).
- **Cloudflare Tunnel**: makes chosen services public without opening router ports. It runs as an app inside Dokploy.

## Dotfiles changes
- `flake.nix`: add the community module `github:el-kurto/nix-dokploy` and pass it through `specialArgs`.
- `host/system/homelab.nix` (new, tracked), imported from the PC's `host/configuration.nix`:
  - Tailscale with `--ssh`, and sleep disabled.
  - The runner, with `ephemeral = true` and `Restart` forced to `always`.
  - The Hermes container, with only `/var/lib/hermes` mounted and no Docker socket.
- `software/dokploy.nix` (new), imported by `host/system/homelab.nix`. It's a NixOS module, so don't import it in `host/home.nix`:
  - Docker with `live-restore = false`, which Dokploy's Swarm mode requires.
  - `services.dokploy` with its three secret files (database, auth, encryption key). The Swarm address is `127.0.0.1`, as in Dokploy's own setup code, so a changing home IP doesn't break it.
- Secrets live in `/var/lib/`, never in git or Nix files.

## First setup on the new PC
1. Clone the repo and create the `host/` files from the templates, as in the README. Copy `/etc/nixos/hardware-configuration.nix` to `host/hardware.nix`.
2. Choose how the PC will run:
   - **Without a screen:** leave `./system/desktop.nix` out of `host/configuration.nix`, and import `../category/server.nix` instead of `../category/desktop.nix` in `host/home.nix`.
   - **With a screen:** keep both desktop files, but turn off the automatic login, which gives anyone with a keyboard your account. In `host/configuration.nix`, change `{ ... }:` to `{ lib, ... }:` and add `services.getty.autologinUser = lib.mkForce null;`.
3. In the BIOS, set it to power on when electricity returns.
4. Create the GitHub organization and its runner token (see GitHub setup below). Set `github_org` in `host/host.nix` and uncomment `./system/homelab.nix` in `host/configuration.nix`.
5. Create the secret files as root (`sudo -i`). Existing ones are kept, because changing the encryption key makes Dokploy's saved data unreadable.
```bash
umask 077; mkdir -p /var/lib/homelab; cd /var/lib/homelab
for f in dokploy-db-password dokploy-auth-secret dokploy-encryption-key; do
  [ -e $f ] || head -c 32 /dev/urandom | sha256sum | head -c 64 > $f
done
read -rsp "Runner token: " t; printf %s "$t" > runner-token
```
6. Rebuild and log in to Tailscale. The Dokploy panel is then at `http://<hostname>:3000`. Create the admin account straight away, because the first visitor gets it.
```bash
sudo nixos-rebuild switch --flake path:.#<hostname>
sudo tailscale up --ssh
```

## Hermes and Claude Code
Set up Hermes (model, chat app and who may message it):
```bash
sudo systemctl stop docker-hermes
sudo docker run -it --rm -v /var/lib/hermes:/opt/data nousresearch/hermes-agent setup
sudo systemctl start docker-hermes
```
Then install Claude Code and `gh` in its persistent home:
```bash
sudo docker exec -it -u hermes -e HOME=/opt/data/home hermes bash
mkdir -p ~/.local/bin /opt/data/.local/bin
curl -fsSL https://claude.ai/install.sh | bash
ln -sf ~/.local/bin/claude /opt/data/.local/bin/claude
curl -fsSL https://github.com/cli/cli/releases/download/v2.108.0/gh_2.108.0_linux_amd64.tar.gz \
  | tar xz -C /opt/data/.local/bin --strip-components=2 --wildcards '*/bin/gh'
export PATH=/opt/data/.local/bin:$PATH
claude         # log in with your subscription, then /exit
gh auth login  # GitHub.com, HTTPS, paste the Hermes token
git config --global user.name hermes
git config --global user.email hermes@localhost
```

- Hermes has a [built-in Claude Code skill](https://hermesagent.com/docs/user-guide/skills/bundled/autonomous-ai-agents/autonomous-ai-agents-claude-code) that runs `claude -p "<task>"` in the project folder.
- **Split the jobs:** Claude Code edits code. Hermes commits, pushes, reads CI and asks you about deploys.
- `claude -p` denies anything that needs approval, so Hermes must pass the allowed tools, such as `Read,Edit,Write`.
- **Sign-in:** the Claude Code login is saved in the persistent home. It does expire, so check it with `claude auth status --text`.
- **Don't let Claude Code see an `ANTHROPIC_API_KEY`**, and don't use `--bare`. With `claude -p`, a key always overrides your subscription and gets billed; `--bare` ignores subscription logins.
- **Terms:** [Anthropic](https://code.claude.com/docs/en/legal-and-compliance) allows signing in to unmodified Claude Code with your own plan and expects ordinary individual use. The page doesn't directly cover another agent driving it, so keep it to your own projects. An API key is the fallback.
- **Hermes' own model:** choose provider `openrouter` with `hermes model`, and put `OPENROUTER_API_KEY` in `/var/lib/hermes/.env`.
  - Pick an open model that is good at tool calling and has at least 64,000 tokens of context, which Hermes' docs give as the minimum for agent use.
  - Give the key a [credit limit with a daily reset](https://openrouter.ai/docs/guides/overview/auth/provisioning-api-keys), because Hermes runs all day.
  - Check your OpenRouter privacy settings before sending private code. Data rules differ by provider.
  - Hermes reads messages, CI logs and your "yes", so don't choose the very cheapest model. A weak one is more likely to skip the approval rule.
- **Keep the two separate:** don't set `ANTHROPIC_BASE_URL` or `ANTHROPIC_AUTH_TOKEN` for OpenRouter in the container. They could redirect Claude Code away from your subscription.
- Keep shared rules in `AGENTS.md`, which Hermes loads, plus a `CLAUDE.md` containing only `@AGENTS.md`.
- The container has no Nix, so the full tests run only in CI. Expect some push-and-fix rounds.

## Monorepos
- **One repo = one Dokploy "Compose" app.** `docker-compose.yml` lists the web API, web UI, workers and so on, each built from its own folder.
- Services in the same repo reach each other by name, such as `http://api:8080`.
- Never publish `ports:` in the compose file. That would open the service on your home network, past the NixOS firewall.
- Set env vars in Dokploy's Environment tab and reference them in the compose file. They aren't passed to containers automatically.
- Use named volumes for data. Folders inside the repo can be wiped on each deploy.
- **Alternative:** one Dokploy "Application" per service. That gives separate deploys and built-in rollback, but more clicking for each service. Start with Compose.

## Public and private services
You choose this per service, so one monorepo can have a public web UI and a private API.

- **Public:** give the service a domain in Dokploy, then add that exact hostname to the Cloudflare Tunnel, pointing to `http://dokploy-traefik:80`.
- **Don't use a wildcard (`*.example.com`) in the tunnel.** Listing each hostname means nothing becomes public by accident.
- **Private to its own repo:** no domain and no ports. Nothing else to do.
- **Private but shared with other apps:** create one Docker network in Dokploy called `internal`. Attach only the shared service and the apps that call it.
- **Give shared services unique names**, such as `billing-api` instead of `api`. If two apps on one network both have an `api`, [Docker may send the request to the wrong one](https://docs.dokploy.com/docs/core/docker-compose/utilities).
- **Turn on Isolated Deployments for every app.** Otherwise Dokploy's default shared network lets every app reach every other one.
- **Still require a token between apps.** A hacked public app on `internal` can reach every service there.
- **Opening a private app yourself (optional):** give it a Dokploy domain, and point that name's DNS at the PC's Tailscale IP with Cloudflare's proxy off. Devices on your home network could also reach it.

Example: `shop-web` is public, `shop-api` is private to its repo, and `billing-api` is private but shared through `internal`.

## GitHub setup
- Use a free organization, so one runner serves all your private repos.
- **Hermes token:** contents and pull requests, write; actions, read. No workflows permission, so it can't change `ci.yml` or `deploy.yml`.
- **Runner token:** organization self-hosted runners, write.
- **Dokploy API key:** save it as a secret in each repo, because [free organizations can't share secrets with private repos](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets). Never give it to Hermes; I found no documented way to limit it to deploys.
- **Template repo:** push the contents of `templates/homelab-app` to a private repo named `app-template`, then tick "Template repository" in its settings. It holds a small working web + API app, both workflows and the agent rules.

## Adding a new project
1. Create the repo from the template.
2. In Dokploy, create a Compose app that tracks `production`. Turn Auto Deploy off and Isolated Deployments on.
3. Public services: add the domain in Dokploy and the hostname in Cloudflare. Shared private services: attach `internal`.
4. Add repo secrets `DOKPLOY_API_KEY` and `DOKPLOY_COMPOSE_ID`. If the app is public, also add the variable `HEALTH_URL`, such as `https://app.example.com/api/healthz`.
5. Tell Hermes what to build.

## Build order
1. Tailscale and Dokploy → the panel opens from your phone over Tailscale.
2. Deploy a sample two-service monorepo by hand → both services respond.
3. Cloudflare Tunnel and the `internal` network → the public service opens from mobile data, the private one doesn't, and a second app can still call the private one. This also proves that Isolated Deployments and `internal` work together, which the docs don't spell out.
4. Runner, `ci.yml` and `deploy.yml` → pushing to `production` deploys, and a red commit is refused.
5. Hermes with Claude Code → a chat message ends in a green commit.
6. Full loop → you say yes in chat and the change goes live.
7. Reboot and restore tests → everything returns, and a backup restores.

## Risks to know about
- **The compose file is powerful.** It can mount folders from your PC, so a bad one could take over the machine. Hermes should show you every change to `docker-compose.yml` or a Dockerfile when it asks to deploy.
- **Your "yes" is a rule, not a lock**, as you've chosen. Hermes can technically push to `production` itself. CI must still pass, and `deploy.yml` can require your PR approval later if an app becomes important.
- **Dokploy doesn't list NixOS as a tested system**, and the module is a community project. If it causes trouble, run Dokploy in a Debian VM; 32 GB RAM leaves room for one.
- **The panel (port 3000) bypasses the NixOS firewall**, so your home network can reach it. Use a strong password and never forward that port.
- **Rollback:** Dokploy only documents it for Applications. For Compose, move `production` back to an earlier green commit. That doesn't undo database changes.
- **Back up** Dokploy's database, `/var/lib/dokploy`, `/var/lib/homelab`, `/var/lib/hermes` and app volumes. The database holds all your projects and settings, and lives in the Docker volume `dokploy_dokploy-postgres-database`, not in `/var/lib/dokploy`. Never change the encryption key.
- **The agent can edit `ci.sh`**, so it could weaken its own tests. The rules make Hermes show you changes to that file too.
- **Update the flake monthly.** GitHub [stops sending jobs to runners over 63 days behind](https://docs.github.com/en/actions/reference/runners/self-hosted-runners).

## Status
- **Done:** `host/system/homelab.nix`, `software/dokploy.nix`, the flake input and `templates/homelab-app`.
- **Tested:** the config evaluates, and the deploy workflow handles success, red CI, failed builds, a wrong commit and an unhealthy app against a fake GitHub and Dokploy.
- **Not tested:** anything on the real PC, including Dokploy starting on NixOS, the runner, Hermes and the networking. The build order above covers these.
