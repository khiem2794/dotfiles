# Hyprland itself: login permissions, portals and graphics drivers. Its config and apps are in home.nix
{ lib, host, ... }: {
  services.getty.autologinUser = lib.mkIf host.autologin host.user;

  programs.hyprland.enable = true;

  programs.dconf.enable = true;
}
