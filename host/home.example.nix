{ ... }: {
  imports = [ ../category/base.nix ];

  home.stateVersion = "26.05";

  home.sessionVariables = {
    EDITOR = "vim";
    VISUAL = "vim";
  };
}
