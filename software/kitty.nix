{ config, pkgs, host, ... }: {
  home.packages = [ (config.lib.nixGL.wrap pkgs.kitty) ];
  xdg.configFile."kitty".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/kitty";
}
