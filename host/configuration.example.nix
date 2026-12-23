# NixOS only. Start from /etc/nixos/configuration.nix and merge in what you need from here.
{ host, ... }: {
  imports = [ ./hardware-configuration.nix ./system/base.nix ] ++ map (name: ./system/${name}.nix) host.system;

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  # Keep the value from /etc/nixos/configuration.nix
  system.stateVersion = "26.05";
}
