{ config, pkgs, host, ... }: {
  home.packages = [ pkgs.fastfetch ];
  xdg.configFile."fastfetch".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/fastfetch";
}
