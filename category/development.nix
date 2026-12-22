{ config, pkgs, pkgsUnstable, ... }: {
  imports = [
    ../software/git.nix
    ../software/herdr.nix
    ../software/lazygit.nix
    ../software/mise.nix
    ../software/nvim.nix
    ../software/tig.nix
  ];

  home.packages = [
    pkgs.uv
    (config.lib.nixGL.wrap pkgs.vscode)
    pkgsUnstable.claude-code
  ];
}
