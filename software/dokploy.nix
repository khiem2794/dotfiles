# NixOS module, not home-manager: imported from host/system/homelab.nix
{ nix-dokploy, ... }: {
  imports = [ nix-dokploy.nixosModules.default ];

  virtualisation.docker = {
    enable = true;
    daemon.settings.live-restore = false; # Not supported by Swarm, which Dokploy uses
  };

  services.dokploy = {
    enable = true;
    database.passwordFile = "/var/lib/homelab/dokploy-db-password";
    auth.secretFile = "/var/lib/homelab/dokploy-auth-secret";
    encryption.keyFile = "/var/lib/homelab/dokploy-encryption-key";
    # Single node, so a changing home IP must not matter
    swarm.advertiseAddress.command = "printf 127.0.0.1";
  };
}
