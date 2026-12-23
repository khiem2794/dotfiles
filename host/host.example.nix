{
  type = "[nixos / home]";
  user = "[pc_username]";
  hostname = "[pc_hostname]";
  arch = "x86_64-linux";
  dotfiles = "[dotfiles_location_relative_to_home]";
  github_org = "[github_org]"; # Only for host/system/homelab.nix
  system = [ "desktop" ]; # NixOS only: files in host/system/, base is always imported
  categories = [ "desktop" "development" ]; # Files in category/
  # software/<name>.nix is used if it exists (flags ignored), else the nixpkgs package.
  # unstable: from nixpkgs-unstable. gui: wrapped with nixGL on non-NixOS.
  software = [
    { name = "bash"; }
    { name = "starship"; }
    { name = "fd"; }
    { name = "jq"; }
    { name = "yazi"; }
    { name = "imv"; gui = true; }
    { name = "mpv"; gui = true; }
    { name = "firefox"; unstable = true; gui = true; }
    { name = "opencode"; unstable = true; }
  ];
  git = {
    name = "[username_for_git]";
    email = "[email_for_git]";
  };
  hypr = {
    vars = {
      browser = "firefox";
      qs_shell = "qs-noctalia";
      screen_mode = "1920x1080@60";
      screen_scale = 1;
    };
    # For a raw Lua value: { _type = "lua-inline"; expr = ''os.getenv("HOME")''; }
    env = {
      XCURSOR_SIZE = "24";
    };
  };
}
