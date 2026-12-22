{ config, pkgs, herdr-nix, host, ... }: {
  home.packages = [ herdr-nix.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  xdg.configFile."herdr/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/herdr/config.toml";
}
