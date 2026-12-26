# Values for this machine. Copy to host.nix and fill in.
#
# type          "nixos" or "home" (standalone home-manager on another distro)
# user          login user name
# hostname      machine name, also the flake target: path:.#<hostname>
# arch          system double, e.g. "x86_64-linux" or "aarch64-linux"
# stateVersion  NixOS release this machine was first installed with, e.g. "26.11", retrieved from `nixos-version` or `home-manager --version`
# dotfiles      dotfiles clone folder location relative to $HOME (e.g. "Repos/dotfiles")
# github_org    only for host/system/homelab.nix
# hermes_shared_folders  only for homelab: folders relative to $HOME that Hermes can read and change, [ ] for none. They must exist. Never share the dotfiles, root builds them. Eg: [ "Repos/work" ]
# system        NixOS only: files in host/system/ (desktop, homelab), base is always imported. Eg: [ "desktop" ]
# category      files in category/ (desktop, development, server), base is always imported. Eg: [ "desktop" "development" ]
# software      software/<name>.nix if it exists (flags ignored), else the nixpkgs package. Eg: software = [ { name = "firefox"; unstable = true; gui = true; } ];
#   name        file or package name
#   unstable    from nixpkgs-unstable
#   gui         wrapped with nixGL on non-NixOS
# git
#   name        commit author name
#   email       commit author email
# hypr          Hyprland settings, used by the desktop category
#   vars
#     browser       command bound to SUPER + F (e.g. "firefox" or "brave-browser --enable-blink-features=MiddleClickAutoscroll")
#     qs_shell      Quickshell module in config/hypr/, e.g. "qs-noctalia"
#     screen_mode   "<width>x<height>@<refresh>" (e.g. "1920x1080@60")
#     screen_scale  monitor scale factor (e.g. 1, 1.5, 2)
#   env         environment variables for the Hyprland session
#               raw Lua value: { _type = "lua-inline"; expr = ''os.getenv("HOME")''; }
{
  type = "";
  user = "";
  hostname = "";
  arch = "x86_64-linux";
  stateVersion = "";
  dotfiles = "";
  github_org = "";
  hermes_shared_folders = [ ];
  system = [ "desktop" ];
  category = [ "desktop" "development" ];
  software = [
    { name = "bash"; }
    { name = "firefox"; unstable = true; gui = true; }
    { name = "brave-origin"; unstable = true; gui = true; }
    { name = "opencode"; unstable = true; }
  ];
  git = {
    name = "";
    email = "";
  };
  hypr = {
    vars = {
      browser = "firefox";
      qs_shell = "qs-noctalia";
      screen_mode = "1920x1080@60";
      screen_scale = 1;
    };
    env = {
      XCURSOR_SIZE = "24";
    };
  };
}
