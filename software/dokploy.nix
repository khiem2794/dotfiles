# NixOS module, not home-manager: imported from host/system/homelab.nix
{ host, nix-dokploy, ... }: {
  imports = [ nix-dokploy.nixosModules.default ];

  virtualisation.docker = {
    enable = true;
    daemon.settings.live-restore = false; # Not supported by Swarm, which Dokploy uses
  };

  services.dokploy = {
    enable = true;
    database.passwordFile = host.homelab.dokploy_db_password_file;
    auth.secretFile = host.homelab.dokploy_auth_secret_file;
    encryption.keyFile = host.homelab.dokploy_encryption_key_file;
    # Single node, so a changing home IP must not matter
    swarm.advertiseAddress.command = "printf 127.0.0.1";
  };
}
