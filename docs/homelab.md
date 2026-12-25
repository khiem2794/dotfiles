# Homelab: you talk to Hermes, Claude Code writes, GitHub tests, Dokploy hosts beta

**Your setup:** a brand new PC with NixOS, 32 GB RAM and 1 TB disk, which is plenty. It hosts **beta**; production lives elsewhere (AWS, Vercel or similar). Some apps are public through your Cloudflare domain; others are private and used only by your other apps. The Dokploy panel stays private on Tailscale.

## The flow
1. You message Hermes: "add login to myapp".
2. Hermes runs Claude Code in that repo, checks the result, then commits and pushes to `main`.
3. The GitHub runner on your PC runs the tests. The result shows on the commit in GitHub.
4. If they pass on `main`, the `beta` job in `ci.yml` tells Dokploy to deploy. It confirms that exact commit went live, then checks the health URL if you set one.
5. Hermes reports back: "abc123 is green and on beta".
6. You try it on beta. When you are happy, you release that commit to production yourself (see Production below).

**Dokploy deploys the tip of `main`**, not a chosen commit. If `main` has moved on by the time the `beta` job starts, the job skips the deploy and leaves it to the newer commit's own run.

## Software
- **Tailscale**: private access to the PC and the Dokploy panel.
- **Docker + Dokploy**: Dokploy brings Traefik, which routes each domain to the right service.
- **GitHub Actions runner**: `services.github-runners` in NixOS.
- **Hermes**: official Docker image, using an open model through OpenRouter.
- **Claude Code and `gh`**: installed inside the Hermes container, in its persistent home (`/opt/data/home`).
- **Cloudflare Tunnel**: makes chosen services public without opening router ports. It runs as a NixOS service (`software/cloudflared.nix`), so it doesn't depend on Dokploy.

## Dotfiles changes
- `flake.nix`: add the community module `github:el-kurto/nix-dokploy` and pass it through `specialArgs`.
- `host/system/homelab.nix` (new, tracked), enabled by `"homelab"` in the PC's `system` list in `host.nix`:
  - Tailscale with `--ssh`, and sleep disabled.
  - The runner, with `ephemeral = true` and `Restart` forced to `always`.
  - The Hermes container, with only `/var/lib/hermes` mounted and no Docker socket.
- `software/dokploy.nix` (new), imported by `host/system/homelab.nix`. It's a NixOS module, so don't import it in `host/home.nix`:
  - Docker with `live-restore = false`, which Dokploy's Swarm mode requires.
  - `services.dokploy` with its three secret files (database, auth, encryption key). The Swarm address is `127.0.0.1`, as in Dokploy's own setup code, so a changing home IP doesn't break it.
- `software/cloudflared.nix` (new), also a NixOS module imported by `host/system/homelab.nix`: the tunnel, using a token file. Hostnames are managed in the Cloudflare dashboard, so a new app needs no rebuild and no hostname ends up in this public repo.
- Secrets live in `/var/lib/`, never in git or Nix files.

## First setup on the new PC
1. Clone the repo and create the `host/` files from the templates, as in the README. Copy `/etc/nixos/hardware-configuration.nix` to `host/hardware.nix`.
2. Choose how the PC will run:
   - **Without a screen:** leave `"desktop"` out of `system` in `host/host.nix`, and use `"server"` instead of `"desktop"` in `category`.
   - **With a screen:** keep both desktop files, but turn off the automatic login, which gives anyone with a keyboard your account. In `host/configuration.nix`, change `{ ... }:` to `{ lib, ... }:` and add `services.getty.autologinUser = lib.mkForce null;`.
3. In the BIOS, set it to power on when electricity returns.
4. Create the GitHub organization and its runner token (see GitHub setup below). Set `github_org` in `host/host.nix` and add `"homelab"` to `system` there.
5. Save the two tokens. For the tunnel, first create one of type Cloudflared in Cloudflare (Zero Trust → Networks → Tunnels). Until a token exists, its service just keeps retrying.
```bash
sudo mkdir -p -m 700 /var/lib/homelab
sudo bash -c 'umask 077; read -rsp "Runner token: " t; printf %s "$t" > /var/lib/homelab/runner-token'
sudo bash -c 'umask 077; read -rsp "Tunnel token: " t; printf %s "$t" > /var/lib/homelab/cloudflared-token'
```
   Dokploy's own secrets are created on the first start. If one goes missing later, Dokploy refuses to start instead of making a new one, because a new encryption key makes its saved data unreadable. Restore the file from a backup.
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
- **Split the jobs:** Claude Code edits code. Hermes commits, pushes, reads CI and asks you before pushing risky files (see Risks).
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

- **Public:** give the service a domain in Dokploy with HTTPS off, because Cloudflare provides it. Then add that exact hostname to the Cloudflare Tunnel, pointing to `http://localhost:80`. Delete any existing DNS record for that name first.
- **Use single-level names** such as `beta-app.example.com`. Cloudflare's free certificate doesn't cover `beta.app.example.com`.
- **Don't use a wildcard (`*.example.com`) in the tunnel.** Listing each hostname means nothing becomes public by accident.
- **If a hostname doesn't resolve**, check its DNS record in Cloudflare. It should be a proxied `CNAME` to `<tunnel-id>.cfargotunnel.com`. Devices can remember a missing name for up to 30 minutes.
- **Private to its own repo:** no domain and no ports. Nothing else to do.
- **Private but shared with other apps:** create one Docker network in Dokploy called `internal`. In each app's Networks section, attach it only to the shared service and the services that call it.
- **Give shared services unique names**, such as `billing-api` instead of `api`. If two apps on one network both have an `api`, [Docker may send the request to the wrong one](https://docs.dokploy.com/docs/core/docker-compose/utilities).
- **Leave Isolated Deployments off.** Dokploy has deprecated it. In a Compose app, only services with a domain join the shared `dokploy-network`; the rest stay private to their app.
- **Services with a domain can reach each other across apps**, so give them unique names too if others call them by name.
- **Don't use "Detach from dokploy-network" on a service its own app calls.** It also removes the service from the app's private network.
- **Still require a token between apps.** A hacked public app on `internal` can reach every service there.
- **Opening a private app yourself (optional):** give it a Dokploy domain, and point that name's DNS at the PC's Tailscale IP with Cloudflare's proxy off. Devices on your home network could also reach it.

Example: `shop-web` is public, `shop-api` is private to its repo, and `billing-api` is private but shared through `internal`.

## GitHub setup
- Use a free organization, so one runner serves all your private repos.
- **Hermes token:** contents and pull requests, write; actions, read. No workflows permission, so it can't change `ci.yml`, and read-only actions means it can't start a production release.
- **Runner token:** organization self-hosted runners, write.
- **Dokploy API key:** save it as a secret in each repo, because [free organizations can't share secrets with private repos](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets). Never give it to Hermes; I found no documented way to limit it to deploys.
- **Dokploy access to the repos:** open the panel by its Tailscale address, then Settings → Git → GitHub. Turn on Organization, create the app, then click its Install icon. GitHub can't send webhooks to a Tailscale address, which is fine because `ci.yml` starts the deploys.
- **Template repo:** push the contents of `templates/homelab-app`, including the hidden `.github` folder, to a private repo named `app-template`, then tick "Template repository" in its settings. It holds a small working web + API app, the workflow and the agent rules.

## Adding a new project
1. Create the repo from the template.
2. In Dokploy, create a Compose app that tracks `main`, and turn Auto Deploy off. When adding a domain, use the Fetch button to load the service names.
3. Public services: add the domain in Dokploy and the hostname in Cloudflare. Shared private services: attach `internal`.
4. In the repo, add the secret `DOKPLOY_API_KEY` and the variable `DOKPLOY_COMPOSE_ID`. Until the variable exists, the `beta` job is skipped. To check the app after each deploy, also add the variable `HEALTH_URL`, such as `https://app.example.com/api/healthz`.
5. Tell Hermes what to build.

## Production (not built yet)
- **Release by hand:** a `deploy-prod.yml` started with GitHub's "Run workflow" button on a tag. A tag alone must not deploy, because Hermes' token can push tags.
- **Run it on GitHub's runners**, so releases work when the homelab is down and production credentials never touch this PC.
- **Ship what beta tested:** build container images once in CI and run the same ones in both places. Vercel builds its own, so there use the same commit.
- **Keep beta separate:** its own database, secrets and API keys, and no production data.
- **AWS:** log in with GitHub's OIDC instead of storing keys.

## Build order
1. Tailscale and Dokploy → the panel opens from your phone over Tailscale.
2. Deploy a sample two-service monorepo by hand → both services respond.
3. Cloudflare Tunnel and the `internal` network → the public service opens from mobile data, the private one doesn't, and a second app can still call the private one.
4. Runner and `ci.yml` → a green push to `main` reaches beta, and a red one doesn't.
5. Hermes with Claude Code → a chat message ends in a green commit.
6. Full loop → you ask for a change in chat and it appears on beta.
7. Reboot and restore tests → everything returns, and a backup restores.

## Dokploy backups
`dokploy-backup` runs every night at 03:00, or at the next boot if the PC was off. It saves Dokploy's database, `/var/lib/dokploy` and `/var/lib/homelab` to `/var/backup/dokploy/<date>`, and deletes backups older than 14 days.

- **Run one now:** `sudo systemctl start dokploy-backup`
- **Check the last one:** `systemctl status dokploy-backup` and `sudo ls -lhR /var/backup/dokploy`
- **Not included:** the data volumes of your apps, and Hermes.
- **Still on the same disk:** copy the backups elsewhere, and keep `dokploy-encryption-key` in your password manager. The backups contain secrets, so encrypt any copy.

Test a backup in a throwaway database. This doesn't touch the real one:
```bash
sudo docker run -d --name restore-test -e POSTGRES_USER=dokploy -e POSTGRES_PASSWORD=test postgres:16
sleep 10
sudo sh -c 'docker exec -i restore-test pg_restore -U dokploy -d dokploy --exit-on-error < "$(ls -d /var/backup/dokploy/????-??-?? | tail -1)/dokploy.dump"'
sudo docker exec restore-test psql -U dokploy -d dokploy -c 'select name from compose'  # lists your Compose apps
sudo docker rm -fv restore-test
```

To restore on a new PC (not tested yet):
1. Before the first rebuild, unpack the files, so the old secrets are used: `sudo tar -C /var/lib -xzf files.tar.gz`
2. Rebuild and wait until the panel opens. Don't create an account.
3. Load the database while Dokploy is stopped:
```bash
sudo docker service scale dokploy_dokploy=0
sudo sh -c 'docker exec -i $(docker ps -q -f label=com.docker.swarm.service.name=dokploy_postgres) pg_restore -U dokploy -d dokploy --clean --if-exists' < dokploy.dump
sudo docker service scale dokploy_dokploy=1
```
4. Deploy each app again.

## Risks to know about
- **The compose file is powerful.** It can mount folders from your PC, so a bad one could take over the machine. A green push to `main` deploys it without asking, so Hermes must show you changes to `docker-compose.yml`, `ci.sh`, `flake.nix` or a Dockerfile before pushing them.
- **That approval is a rule, not a lock.** Hermes can technically push those files without asking.
- **Dokploy doesn't list NixOS as a tested system**, and the module is a community project. If it causes trouble, run Dokploy in a Debian VM; 32 GB RAM leaves room for one.
- **The panel (port 3000) bypasses the NixOS firewall**, so your home network can reach it. Use a strong password and never forward that port.
- **Rollback:** on beta, `git revert` the commit and push. That doesn't undo database changes.
- **Only Dokploy is backed up**, and on the same disk (see Dokploy backups). Copy that somewhere else, and back up `/var/lib/hermes` and app volumes yourself. Never change the encryption key.
- **The agent can edit `ci.sh`**, so it could weaken its own tests. This is another reason the rules make Hermes show you changes to it.
- **Update the flake monthly.** GitHub [stops sending jobs to runners over 63 days behind](https://docs.github.com/en/actions/reference/runners/self-hosted-runners).

## Status
- **Done:** `host/system/homelab.nix`, `software/dokploy.nix`, `software/cloudflared.nix`, the flake input and `templates/homelab-app`.
- **Tested:** the `beta` job handles success, a newer `main`, failed builds, a wrong commit, an unhealthy app and a bad API key against a fake GitHub and Dokploy. On the real PC, Dokploy runs, serves a sample app publicly through the tunnel, and the runner passes CI jobs. The secrets and backup scripts work in temporary folders with a fake Docker.
- **Not tested:** a real beta deploy through GitHub, a real backup and restore, Hermes and the `internal` network. The build order above covers these.
- **Not built:** production releases.
