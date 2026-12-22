{ pkgs, ... }: {
  home.packages = with pkgs; [
    gcc gnumake
    playerctl
    imagemagick
    nerd-fonts.jetbrains-mono
    material-symbols
  ];
}
