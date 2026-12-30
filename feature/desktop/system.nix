{ pkgs, ... }: {
  imports = [ ../display/system.nix ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  environment.systemPackages = with pkgs; [
    brightnessctl
    libnotify
  ];
}
