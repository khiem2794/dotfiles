{ nixgl, ... }: {
  programs.home-manager.enable = true;

  targets.genericLinux = {
    enable = true;
    nixGL = {
      packages = nixgl.packages;
      defaultWrapper = "mesa";
    };
  };
}
