{ config, pkgs, ... }: {
  imports = [
    ../display/home.nix
    ../../software/flameshot.nix
    ../../software/zellij.nix
  ];

  home.packages = with pkgs; [
    playerctl
    imagemagick

    (config.lib.nixGL.wrap imv)
    (config.lib.nixGL.wrap mpv)
  ];
}
