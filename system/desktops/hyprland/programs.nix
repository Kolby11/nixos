{ config, pkgs, pkgs-unstable, lib, ... }:

{
  programs = {
    hyprland = {
      enable = true;
      withUWSM = true;
      package = pkgs-unstable.hyprland;
      portalPackage = pkgs-unstable.callPackage ../../../pkgs/xdg-desktop-portal-hyprland {
        # 1.5.0 needs the workspace-capture protocol from hyprland-protocols 0.8.0.
        hyprland-protocols = pkgs-unstable.hyprland-protocols.overrideAttrs (old: rec {
          version = "0.8.0";
          src = pkgs-unstable.fetchFromGitHub {
            owner = "hyprwm";
            repo = "hyprland-protocols";
            tag = "v${version}";
            hash = "sha256-g09dB6NCTzD4F6YgYrGXRhUfG52xwxUtlMAbHvv/1gE=";
          };
          nativeBuildInputs = [ pkgs-unstable.cmake ];
        });
      };
    };
    hyprlock.enable = true;
    uwsm.waylandCompositors.hyprland = {
      prettyName = "Hyprland";
      comment = "Hyprland compositor managed by UWSM";
      # UWSM derives XDG_CURRENT_DESKTOP from the binary's basename, so
      # pointing it at start-hyprland directly yields "start-hyprland", while
      # pointing it at Hyprland skips the watchdog (and Hyprland warns).
      # A wrapper *named* Hyprland that execs start-hyprland satisfies both.
      binPath = lib.mkForce "${pkgs.writeShellScriptBin "Hyprland" ''
        exec /run/current-system/sw/bin/start-hyprland \
          --path /run/current-system/sw/bin/Hyprland -- "$@"
      ''}/bin/Hyprland";
    };
  };
}
