# Values for this machine. Copy to host.nix and fill in.
#
# type          "nixos" or "home" (standalone home-manager on another distro)
# user          login user name
# hostname      machine name, also the flake target: path:.#<hostname>
# arch          system double, e.g. "x86_64-linux" or "aarch64-linux"
# stateVersion  NixOS release this machine was first installed with, e.g. "26.11", retrieved from `nixos-version` or `home-manager --version`
# dotfiles      dotfiles clone folder location relative to $HOME (e.g. "Repos/dotfiles")
# timezone      e.g. "Asia/Ho_Chi_Minh", list them with `timedatectl list-timezones` (NixOS only)
# autologin     log in without a password on the PC's own screen, only used with the "display" or "desktop" feature. Use false on a homelab
# generations   how many NixOS versions to keep in the boot menu to roll back to
# homelab       settings for the "homelab" feature, see feature/homelab/README.md
#   github_orgs            your GitHub orgs, { } for none
#     runner               true to run this org's CI jobs on this machine, false for no runner
#     runner_token_file    only for runner = true: file holding the org's runner token. Quote the path, or Nix can copy the token into the world-readable store. Create the file as root before rebuilding
#   *_file                 files holding the other secrets, same rules as runner_token_file. How to create them: feature/homelab/README.md
#     dokploy_db_password_file, dokploy_auth_secret_file
#     dokploy_encryption_key_file  never change or lose this key, Dokploy's saved data can't be read without it
#     cloudflared_token_file       token of the Cloudflare Tunnel
#   hermes_shared_folders  folders relative to $HOME that Hermes can read and change, [ ] for none. They must exist. Never share the dotfiles, root builds them. Eg: [ "Repos/work" ]
# features      what this machine is for, any of the names below. Each loads feature/<name>/home.nix and, on NixOS, feature/<name>/system.nix, whichever exist. base is always loaded
#   display     Hyprland, bar, terminal, clipboard
#   desktop     display plus Bluetooth, screenshots, media apps
#   development git, editor, language tools
#   homelab     Dokploy, Hermes, CI runner, Cloudflare Tunnel (NixOS only), see feature/homelab/README.md
#   server      zellij, for a machine without a screen
# software      software/<name>.nix if it exists (flags ignored), else the nixpkgs package. Eg: software = [ { name = "firefox"; unstable = true; gui = true; } ];
#   name        file or package name
#   unstable    from nixpkgs-unstable
#   gui         wrapped with nixGL on non-NixOS
# git
#   name        commit author name
#   email       commit author email
# hypr          Hyprland settings, used by the display feature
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
  timezone = "Asia/Ho_Chi_Minh";
  autologin = true;
  generations = 2;
  homelab = {
    github_orgs = {
      org-1 = {
        runner = true;
        runner_token_file = "/var/lib/homelab/runner-token-org-1";
      };
      org-2 = {
        runner = false;
      };
    };
    dokploy_db_password_file = "/var/lib/homelab/dokploy-db-password";
    dokploy_auth_secret_file = "/var/lib/homelab/dokploy-auth-secret";
    dokploy_encryption_key_file = "/var/lib/homelab/dokploy-encryption-key";
    cloudflared_token_file = "/var/lib/homelab/cloudflared-token";
    hermes_shared_folders = [ "Repos/org-1" "Repos/org-2" ];
  };
  features = [ "desktop" "development" ];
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
