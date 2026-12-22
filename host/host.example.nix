{
  type = "[nixos / home]";
  user = "[pc_username]";
  hostname = "[pc_hostname]";
  arch = "x86_64-linux";
  dotfiles = "[dotfiles_location_relative_to_home]";
  github_org = "[github_org]"; # Only for host/system/homelab.nix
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
