# NixOS module for the always-on PC, imported from host/configuration.nix. See docs/homelab.md.
{ lib, pkgs, host, ... }:
let
  secrets = "/var/lib/homelab";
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
      volumes = [ "/var/lib/hermes:/opt/data" ];
    };
  };

  systemd.tmpfiles.rules = [
    "d ${secrets} 0700 root root"
    "d /var/lib/hermes 0700 10000 10000"
  ];
}
