{ config, pkgs, pkgsUnstable, ... }: {
  imports = [
    ../software/clipboard.nix
    ../software/fastfetch.nix
    ../software/flameshot.nix
    ../software/hyprland.nix
    ../software/kitty.nix
    ../software/quickshell.nix
    ../software/zellij.nix
  ];

  home.packages = with pkgs; [
    playerctl
    imagemagick
    nerd-fonts.jetbrains-mono
    material-symbols

    (config.lib.nixGL.wrap pkgsUnstable.brave-origin)
  ];
}
