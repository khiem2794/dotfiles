# home-manager entry point for this machine. Copy to home.nix.
{ host, ... }: {
  imports = [ ../feature/base/home.nix ];

  home.stateVersion = host.stateVersion;

  home.sessionVariables = {
    EDITOR = "vim";
    VISUAL = "vim";
  };
}
