# NixOS module for the always-on PC, imported from host/configuration.nix. See docs/homelab.md.
{ lib, pkgs, host, ... }:
let
  secrets = "/var/lib/homelab";
in {
  imports = [ ../../software/dokploy.nix ../../software/cloudflared.nix ../../software/hermes.nix ];

  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = true;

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

  systemd.tmpfiles.rules = [
    "d ${secrets} 0700 root root"
  ];
}
