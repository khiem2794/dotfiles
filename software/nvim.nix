{ config, pkgs, host, ... }: {
  home.packages = with pkgs; [ neovim tree-sitter ripgrep ];
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/nvim";
}
