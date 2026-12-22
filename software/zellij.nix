{ config, lib, pkgs, host, ... }: {
  home.packages = lib.optionals (host.type == "nixos") [ pkgs.zellij ];
  xdg.configFile."zellij".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/zellij";
}
