# NixOS only. Start from /etc/nixos/configuration.nix and import what you need from system/.
{ ... }: {
  imports = [
    ./hardware.nix
    ../system/base.nix
    ../system/desktop.nix
    ../system/laptop.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.gc.options = "--delete-older-than 14d";

  # Keep the value from /etc/nixos/configuration.nix
  system.stateVersion = "26.05";
}
