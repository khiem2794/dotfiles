# NixOS module, not home-manager: imported from host/system/homelab.nix
{ lib, pkgs, pkgsUnstable, host, hermes-agent, ... }:
let
  shared = "/srv/hermes"; # "Repos/foo" in your home is /srv/hermes/Repos/foo for Hermes
in {
  imports = [ hermes-agent.nixosModules.default ];

  # Runs as its own user. Keys are in /var/lib/hermes/.hermes/.env, the model is chosen in chat
  services.hermes-agent = {
    enable = true;
    addToSystemPackages = true; # The hermes command, run it with: sudo -iu hermes hermes
    extraPackages = [ pkgsUnstable.claude-code pkgs.gh ];
    # Web UI, for this PC and Tailscale. The firewall keeps it off the home network. Listening beyond
    # localhost also makes Hermes ask for a password, which is in the same .env
    settings.webapp = {
      enabled = true;
      host = "0.0.0.0";
    };
  };

  # The only folders in your home that Hermes can open. The idmap swaps the login user and hermes,
  # so both can edit the files and everything stays owned by the login user on disk.
  # A service and not fileSystems, because the user IDs are only known at runtime
  systemd.services.hermes-shared-folders = {
    path = [ pkgs.util-linux ];
    unitConfig.RequiresMountsFor = [ "/home/${host.user}" "/srv" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      mkdir -p ${shared}
      users="u:$(id -u ${host.user}):$(id -u hermes):1"
      groups="g:$(id -g ${host.user}):$(id -g hermes):1"
      share() {
        mkdir -p "$2"
        mount --bind -o "nosuid,nodev,X-mount.idmap=$users $groups" "$1" "$2"
      }
    '' + lib.concatMapStrings (folder: ''
      share ${lib.escapeShellArgs [ "/home/${host.user}/${folder}" "${shared}/${folder}" ]}
    '') host.homelab.hermes_shared_folders;
    # Also runs when a mount above fails
    postStop = lib.concatMapStrings (folder: ''
      if mountpoint -q ${lib.escapeShellArg "${shared}/${folder}"}; then
        umount -l ${lib.escapeShellArg "${shared}/${folder}"}
      fi
    '') host.homelab.hermes_shared_folders;
  };

  systemd.services.hermes-agent = {
    # The module locks all settings, so the web UI can't edit agents. This unlocks them.
    # A rebuild keeps those edits, except where they clash with settings in this file
    environment.HERMES_MANAGED = lib.mkForce "false";
    requires = [ "hermes-shared-folders.service" ];
    after = [ "hermes-shared-folders.service" ];
    serviceConfig.ReadWritePaths = [ shared ];
  };
}
