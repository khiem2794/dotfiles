# The package comes from programs.hyprland in feature/display/system.nix, or from the distro on non-NixOS.
{ config, lib, host, ... }: {
  xdg.configFile."hypr/hyprland.lua".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/hypr/hyprland.lua";
  xdg.configFile."hypr/qs-noctalia.lua".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/hypr/qs-noctalia.lua";
  xdg.configFile."hypr/assets".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/hypr/assets";
  xdg.configFile."hypr/var.lua".text = "return " + lib.generators.toLua { } host.hypr.vars;
  xdg.configFile."hypr/env.lua".text = "return " + lib.generators.toLua { } host.hypr.env;
}
