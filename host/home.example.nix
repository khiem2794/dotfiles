{ config, pkgs, pkgsUnstable, nixgl, host, ... }: {
  imports = [
    ../software/bash.nix
    ../software/clipboard.nix
    ../software/editor.nix
    ../software/fastfetch.nix
    ../software/flameshot.nix
    ../software/git.nix
    ../software/herdr.nix
    ../software/hyprland.nix
    ../software/kitty.nix
    ../software/lazygit.nix
    ../software/mise.nix
    ../software/nvim.nix
    ../software/quickshell.nix
    ../software/starship.nix
    ../software/tig.nix
    ../software/zellij.nix
  ];

  home.username = host.user;
  home.homeDirectory = "/home/${host.user}";
  home.stateVersion = "26.05";

  # Software without a config
  home.packages = with pkgs; [
    fd jq gcc gnumake uv
    yazi imv mpv playerctl
    imagemagick
    nerd-fonts.jetbrains-mono
    material-symbols

    pkgsUnstable.firefox
    pkgsUnstable.claude-code
  ];

  # Non-NixOS only
  # programs.home-manager.enable = true;
  # targets.genericLinux = {
  #   enable = true;
  #   nixGL = {
  #     packages = nixgl.packages;
  #     defaultWrapper = "mesa";
  #   };
  # };
}
