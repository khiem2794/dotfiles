<h1 align=center>NixOS Hyprland Dotfiles</h1>

<div align="center">
<a href="#layout">Layout</a> - <a href="#setup">Setup</a> - <a href="#new-software">New software</a> - <a href="#homelab">Homelab</a>
</div>

---

<h2 id="layout">1. Layout</h2>

  ```
    flake.nix          # builds one config from host/
    host/              # this machine: *.nix is git-ignored, *.example.nix is the template
      host.nix         # values: user, hostname, type, package and module lists, git, hypr
      home.nix         # imports category/base.nix, plus session variables
      configuration.nix, hardware-configuration.nix  # NixOS only
      system/          # tracked NixOS modules: base, desktop, homelab, plus homelab.md (plan and setup)
    category/          # base (shared home-manager setup) and groups of software: desktop, development, server
    software/          # one file per app: package + config link (dokploy.nix and cloudflared.nix are NixOS modules)
    config/            # raw app configs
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
    cp /etc/nixos/hardware-configuration.nix host/hardware-configuration.nix

    # host/*.nix is untracked, so use a path: flake reference, not .#
    sudo nixos-rebuild switch --flake path:.#<hostname>      # type = "nixos"
    home-manager switch -b backup --flake path:.#<hostname>  # type = "home"

    # First run of home-manager, before it is installed
    nix run home-manager/release-26.05 -- switch -b backup --flake path:.#<hostname>
  ```

  Configs linked with `mkOutOfStoreSymlink` (nvim, kitty, hypr, ...) point at the repo, so edits apply without a rebuild. The `hypr` values in `host.nix` do need one. `dotfiles` in `host.nix` must match the clone location relative to `$HOME`.

<h2 id="new-software">3. Adding software</h2>

  Pick what a machine gets with the lists in `host.nix`. `base` is always imported, both in `category/` and `host/system/`.

  ```nix
    category = [ "desktop" "development" ];  # category/<name>.nix
    software = [                               # software/<name>.nix if it exists, else from nixpkgs
      { name = "jq"; }
      { name = "opencode"; unstable = true; }  # from nixpkgs-unstable
      { name = "zed-editor"; gui = true; }     # wrapped with nixGL on non-NixOS
    ];
    system = [ "desktop" ];                    # NixOS only: host/system/<name>.nix
  ```

  - No config: add `{ name = "<nixpkgs name>"; }` to `software`, with `unstable = true` and/or `gui = true` as needed.
  - With a config: put the raw files in `config/<app>/`, add `software/<app>.nix` with the package and link, then add `{ name = "<app>"; }` to `software` in `host.nix` (`unstable` and `gui` are ignored here, the file decides), or import it in a file in `category/`.
  - Only for non-NixOS systems: add it to `category/base.nix`, guarded by `host.type == "home"`.
  - Needs NixOS itself (services, drivers): add `host/system/<name>.nix` and list it in `system` in `host.nix`, or edit `host/configuration.nix`.

<h2 id="homelab">4. Homelab</h2>

  `host/system/homelab.nix` turns a NixOS machine into an always-on server with Hermes, Dokploy and a GitHub Actions runner. It is a NixOS module, so add `"homelab"` to `system` and fill in `homelab` in `host.nix`. Setup steps and design are in [host/system/homelab.md](host/system/homelab.md).
