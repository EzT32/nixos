# modules/gui/hyprland/mirror.nix
{ inputs, ... }:
let
  inherit (inputs.self.lib.hypr) bind exec;
in
{
  den.aspects.hyprland-mirror = {
    provides.to-users.homeManager =
      { lib, pkgs, ... }:
      let
        toggleMirror = pkgs.writeShellApplication {
          name = "toggle-mirror";
          runtimeInputs = with pkgs; [
            jq
            libnotify
          ];
          text = builtins.readFile ./scripts/toggle-mirror.sh;
        };
      in
      {
        home.packages = [ toggleMirror ];

        wayland.windowManager.hyprland.settings.bind = [
          (bind "SUPER + SHIFT + P" (exec (lib.getExe toggleMirror)))
        ];
      };
  };
}
