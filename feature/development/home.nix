{ lib, pkgs, pkgsUnstable, host, ... }: {
  imports = [
    ../../software/git.nix
    ../../software/herdr.nix
    ../../software/lazygit.nix
    ../../software/mise.nix
    ../../software/nvim.nix
    ../../software/tig.nix
  ];

  home.packages = [
    pkgs.uv
    pkgsUnstable.claude-code
  ] ++ lib.optionals (host.type == "nixos") [ pkgs.gcc pkgs.gnumake pkgsUnstable.vscode ];
}
