# Graphical session: Hyprland's config, bar, terminal, clipboard and fonts.
# On NixOS, system.nix installs Hyprland itself
{ pkgs, ... }: {
  imports = [
    ../../software/clipboard.nix
    ../../software/hyprland.nix
    ../../software/kitty.nix
    ../../software/quickshell.nix
  ];

  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    material-symbols
  ];
}
