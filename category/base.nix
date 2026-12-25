# Imported by host/home.nix on every machine.
{ config, lib, pkgs, pkgsUnstable, host, nixgl, ... }:
let
  module = entry: ../software/${entry.name}.nix;
  hasModule = entry: builtins.pathExists (module entry);
  package = { name, unstable ? false, gui ? false }:
    let pkg = lib.getAttrFromPath (lib.splitString "." name) (if unstable then pkgsUnstable else pkgs);
    in if gui then config.lib.nixGL.wrap pkg else pkg;
in {
  imports = [ ../software/fastfetch.nix ../software/starship.nix ]
  ++ map (name: ./${name}.nix) host.category
  ++ map module (builtins.filter hasModule host.software);

  home.username = host.user;
  home.homeDirectory = "/home/${host.user}";

  # Non-NixOS only
  programs.home-manager.enable = host.type == "home";
  targets.genericLinux = lib.mkIf (host.type == "home") {
    enable = true;
    nixGL = {
      packages = nixgl.packages;
      defaultWrapper = "mesa";
    };
  };
  services.home-manager.autoExpire = {
    enable = host.type == "home";
    frequency = "weekly";
    timestamp = "-14 days";
    store.cleanup = true;
  };

  home.packages = (with pkgs; [ fd jq yazi ]) ++ map package (builtins.filter (entry: !hasModule entry) host.software);
}
