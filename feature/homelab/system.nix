# NixOS module for the always-on PC, loaded by the "homelab" feature. See README.md in this folder.
{ lib, pkgs, host, ... }:
let
  secrets = "/var/lib/homelab";
in {
  imports = [ ./dokploy.nix ./cloudflared.nix ./hermes.nix ];

  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = true;

  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
  };

  # One runner per org, because a runner can only register with one
  services.github-runners = lib.mapAttrs (org: cfg: {
    enable = true;
    url = "https://github.com/${org}";
    tokenFile = cfg.runner_token_file;
    ephemeral = true;
    replace = true;
    extraPackages = with pkgs; [ curl jq ];
    # Upstream restarts only on success, so booting without network would leave CI dead
    serviceOverrides = {
      Restart = lib.mkForce "always";
      RestartSec = 30;
    };
  }) (lib.filterAttrs (org: cfg: cfg.runner) host.homelab.github_orgs);

  systemd.tmpfiles.rules = [
    "d ${secrets} 0700 root root"
  ];
}
