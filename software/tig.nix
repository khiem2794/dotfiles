{ config, pkgs, host, ... }: {
  home.packages = [ pkgs.tig ];
  xdg.configFile."tig".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/tig";
}
