{ pkgs, host, ... }: {
  networking.hostName = host.hostname;
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Ho_Chi_Minh";

  users.users.${host.user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      libffi
    ];
  };

  environment.systemPackages = with pkgs; [ vim wget git unzip ];

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
  };
}
