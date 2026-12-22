# NixOS only. Start from /etc/nixos/configuration.nix and merge in what you need from here.
{ ... }: {
  imports = [
    ./hardware.nix
    ./system/base.nix
    ./system/desktop.nix
    # ./system/homelab.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  # Keep the value from /etc/nixos/configuration.nix
  system.stateVersion = "26.05";
}
