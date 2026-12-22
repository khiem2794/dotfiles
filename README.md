<h1 align=center>NixOS Hyprland Dotfiles</h1>

<div align="center">
<a href="#layout">Layout</a> - <a href="#setup">Setup</a> - <a href="#new-software">New software</a> - <a href="#homelab">Homelab</a>
</div>

---

<h2 id="layout">1. Layout</h2>

  ```
    flake.nix          # builds one config from host/
    host/              # this machine: *.nix is git-ignored, *.example.nix is the template
      host.nix         # values: user, hostname, type, git, hypr
      home.nix         # picks from category/ and software/, plus packages without a config
      configuration.nix, hardware.nix  # NixOS only
      system/          # tracked NixOS modules: base, desktop, homelab
    category/          # groups of software: desktop, development, server, generic-linux
    software/          # one file per app: package + config link (dokploy.nix is a NixOS module)
    config/            # raw app configs
    docs/              # homelab plan and setup
    templates/         # starting point for repos hosted on the homelab
    hosts/             # old per-machine files, kept until each machine has moved to host/
  ```

  `type` in `host.nix` is `nixos` (NixOS + home-manager module) or `home` (standalone home-manager on another distro, GUI apps wrapped with nixGL).

<h2 id="setup">2. Setup</h2>

  ```bash
    git clone <repo> ~/Repos/dotfiles && cd ~/Repos/dotfiles

    # Create the files for this machine, then fill them in
    cp host/host.example.nix host/host.nix
    cp host/home.example.nix host/home.nix

    # type = "nixos" only
    cp host/configuration.example.nix host/configuration.nix
    cp /etc/nixos/hardware-configuration.nix host/hardware.nix

    # host/*.nix is untracked, so use a path: flake reference, not .#
    sudo nixos-rebuild switch --flake path:.#<hostname>      # type = "nixos"
    home-manager switch -b backup --flake path:.#<hostname>  # type = "home"

    # First run of home-manager, before it is installed
    nix run home-manager/release-26.05 -- switch -b backup --flake path:.#<hostname>
  ```

  Configs linked with `mkOutOfStoreSymlink` (nvim, kitty, hypr, ...) point at the repo, so edits apply without a rebuild. The `hypr` values in `host.nix` do need one. `dotfiles` in `host.nix` must match the clone location relative to `$HOME`.

<h2 id="new-software">3. Adding software</h2>

  - No config: add the package to `home.packages` in `host/home.nix`.
  - With a config: put the raw files in `config/<app>/`, add `software/<app>.nix` with the package and link, then import it in `host/home.nix` or a file in `category/`.
  - Only for non-NixOS systems: add it to `category/generic-linux.nix`.
  - Needs NixOS itself (services, drivers): add it to `host/system/` or `host/configuration.nix`.

<h2 id="homelab">4. Homelab</h2>

  `host/system/homelab.nix` turns a NixOS machine into an always-on server with Hermes, Dokploy and a GitHub Actions runner. It is a NixOS module, so import it in `host/configuration.nix` and set `github_org` in `host.nix`. Setup steps and design are in [docs/homelab.md](docs/homelab.md).
