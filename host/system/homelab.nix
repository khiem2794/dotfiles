# NixOS module for the always-on PC, imported from host/configuration.nix. See docs/homelab.md.
{ lib, pkgs, pkgsUnstable, host, ... }:
let
  secrets = "/var/lib/homelab";
  hermesGitConfig = pkgs.writeText "hermes-gitconfig" ''
    [user]
      name = hermes
      email = hermes@piosu.com
    [credential "https://github.com"]
      helper = !gh auth git-credential
    # The container has no SSH key, so it uses HTTPS for clones made with SSH
    [url "https://github.com/"]
      insteadOf = git@github.com:
  '';
in {
  imports = [ ../../software/dokploy.nix ../../software/cloudflared.nix ];

  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = true;

  environment.shellAliases.hermes = "sudo docker exec -it hermes hermes";

  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
  };

  services.github-runners.homelab = {
    enable = true;
    url = "https://github.com/${host.github_org}";
    tokenFile = "${secrets}/runner-token";
    ephemeral = true;
    replace = true;
    extraPackages = with pkgs; [ curl jq ];
    # Upstream restarts only on success, so booting without network would leave CI dead
    serviceOverrides = {
      Restart = lib.mkForce "always";
      RestartSec = 30;
    };
  };

  virtualisation.oci-containers = {
    backend = "docker";
    containers.hermes = {
      image = "nousresearch/hermes-agent:latest";
      cmd = [ "gateway" "run" ];
      # Run as the login user (1000:100), so both can edit the files
      environment = {
        HERMES_UID = "1000";
        HERMES_GID = "100";
      };
      volumes = [
        "/var/lib/hermes:/opt/data"
        "/home/${host.user}/Repos:/home/${host.user}/Repos"
        # Read-only, because root builds the dotfiles
        "/home/${host.user}/${host.dotfiles}:/home/${host.user}/${host.dotfiles}:ro"
        # Claude Code and gh from Nix. They need the store for their libraries
        "/nix/store:/nix/store:ro"
        "${pkgsUnstable.claude-code}/bin/claude:/usr/local/bin/claude:ro"
        "${pkgs.gh}/bin/gh:/usr/local/bin/gh:ro"
        "${hermesGitConfig}:/etc/gitconfig:ro"
      ];
    };
  };

  systemd.tmpfiles.rules = [
    "d ${secrets} 0700 root root"
    "d /var/lib/hermes 0700 1000 100"
  ];
}
