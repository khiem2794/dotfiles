# Imported by host/home.nix on every machine.
{ config, lib, pkgs, pkgsUnstable, host, nixgl, ... }:
let
  # A feature folder has home.nix (home-manager), system.nix (NixOS only), or both
  feature = name:
    if !builtins.pathExists ../${name} then throw "host.nix: unknown feature \"${name}\", no feature/${name}/"
    else if builtins.pathExists ../${name}/home.nix then [ ../${name}/home.nix ]
    else if host.type == "home" then throw "host.nix: feature \"${name}\" is NixOS only, remove it or set type = \"nixos\""
    else [ ];
  module = entry: ../../software/${entry.name}.nix;
  hasModule = entry: builtins.pathExists (module entry);
  package = { name, unstable ? false, gui ? false }:
    let pkg = lib.getAttrFromPath (lib.splitString "." name) (if unstable then pkgsUnstable else pkgs);
    in if gui then config.lib.nixGL.wrap pkg else pkg;
in {
  imports = [ ../../software/fastfetch.nix ../../software/starship.nix ]
  ++ lib.concatMap feature host.features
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
