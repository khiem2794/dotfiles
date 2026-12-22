{ config, pkgs, ... }: {
  services.flameshot = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.flameshot;
    settings = {
      General = {
        savePath = "${config.home.homeDirectory}/Pictures/Screenshots";
        showHelp = false;
        useGrimAdapter = true;
        saveAsFileExtension = "png";
      };
    };
  };
}
