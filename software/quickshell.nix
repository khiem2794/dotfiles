{ config, lib, pkgs, host, ... }: {
  home.packages = lib.optionals (host.type == "nixos") (with pkgs; [
    quickshell
    qt6.qtsvg
    qt6.qtimageformats
    qt6.qt5compat
    qt6.qtmultimedia
    qt6.qtdeclarative
    qt6.qtpositioning

    # Programs Noctalia runs
    cava      # audio visualizer
    python3   # Bluetooth pairing
    wlsunset  # night light
  ]);
  xdg.configFile."quickshell".source =
    config.lib.file.mkOutOfStoreSymlink "/home/${host.user}/${host.dotfiles}/config/quickshell";
}
