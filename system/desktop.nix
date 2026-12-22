{ pkgs, host, ... }: {
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
  programs.dconf.enable = true;

  services.getty.autologinUser = host.user;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  environment.systemPackages = with pkgs; [ brightnessctl libnotify ];
}
