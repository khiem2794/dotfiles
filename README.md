<h1 align=center>NixOS Hyprland Dotfiles</h1>

<div align="center">
<a href="#layout">Layout</a> - <a href="#setup">Setup</a> - <a href="#new-software">New software</a>
</div>

---

<h2 id="layout">1. Layout</h2>

  ```
    flake.nix          # builds one config from host/
    host/              # this machine: *.nix is git-ignored, *.example.nix is the template
      host.nix         # values: user, hostname, type, git, hypr
      home.nix         # picks from system/, category/ and software/, plus packages without a config
      configuration.nix, hardware.nix  # NixOS only
    system/            # system-specific packages and config: nixos, generic-linux
    category/          # groups of software: desktop, development
    software/          # one file per app: package + config link
    config/            # raw app configs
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
  - Only for one kind of system: add it to `system/nixos.nix` or `system/generic-linux.nix`.
  - Needs NixOS itself (services, drivers): add it to `host/configuration.nix`.
