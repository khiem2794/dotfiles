# NixOS module, not home-manager: imported from host/system/homelab.nix
# Hostnames are managed in the Cloudflare dashboard
{ pkgs, host, ... }: {
  systemd.services.cloudflared = {
    description = "Cloudflare Tunnel";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token-file %d/token";
      LoadCredential = "token:${host.homelab.cloudflared_token_file}";
      DynamicUser = true;
      Restart = "always";
      RestartSec = 30;
    };
  };
}
