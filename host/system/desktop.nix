{ lib, pkgs, host, ... }: {
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  services.getty.autologinUser = lib.mkIf host.autologin host.user;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  programs.hyprland.enable = true;

  programs.dconf.enable = true;

  environment.systemPackages = with pkgs; [
    brightnessctl
    libnotify
  ];
}
