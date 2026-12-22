{ config, lib, pkgs, host, ... }: {
  home.packages = lib.optionals (host.type == "nixos") [ pkgs.fastfetch ];
  xdg.configFile."fastfetch".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/fastfetch";
}
