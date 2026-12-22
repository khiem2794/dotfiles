{ config, pkgs, pkgsUnstable, host, ... }: {
  imports = [
    (if host.type == "home" then ../category/generic-linux.nix else {})

    ../category/desktop.nix
    ../category/development.nix

    ../software/bash.nix
    ../software/starship.nix
  ];

  home.username = host.user;
  home.homeDirectory = "/home/${host.user}";
  home.stateVersion = "26.05";

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  home.packages = with pkgs; [
    fd jq yazi
    (config.lib.nixGL.wrap imv)
    (config.lib.nixGL.wrap mpv)

    (config.lib.nixGL.wrap pkgsUnstable.firefox)
  ];
}
