{ lib, pkgs, host, ... }: {
  # Unknown feature names are reported by home.nix
  imports = lib.filter builtins.pathExists (map (name: ../${name}/system.nix) host.features);

  boot.kernelPackages = pkgs.linuxPackages_latest;

  time.timeZone = host.timezone;

  networking.hostName = host.hostname;
  networking.networkmanager.enable = true;
  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--ssh" ];
  };

  users.users.${host.user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  nixpkgs.config.allowUnfree = true;

  environment.localBinInPath = true;

  environment.systemPackages = with pkgs; [
    vim wget git unzip
  ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      libffi
    ];
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
}
