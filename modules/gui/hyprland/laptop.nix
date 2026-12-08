# modules/gui/hyprland/laptop.nix
{ den, inputs, ... }:
let
  inherit (inputs.self.lib.hypr) bindWith exec;
  scale = 1.5;
in
{
  den.aspects.hyprland-laptop = {
    includes = [ den.aspects.hyprland-mirror ];

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.brightnessctl ];
        environment.sessionVariables.GDK_SCALE = toString scale;
      };

    provides.to-users.homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        step = toString config.hyprland.laptop.brightnessStep;
        repeating = bindWith { repeating = true; };

        toggleMic = pkgs.writeShellApplication {
          name = "toggle-mic";
          runtimeInputs = with pkgs; [
            wireplumber
            brightnessctl
          ];
          text = builtins.readFile ./scripts/toggle-mic.sh;
        };
      in
      {
        options.hyprland.laptop.brightnessStep = lib.mkOption {
          type = lib.types.int;
          default = 10;
          description = "Percentage change in brightness";
          example = 10;
        };

        config.wayland.windowManager.hyprland.settings = {
          monitor = [
            {
              output = "eDP-1";
              mode = "preferred";
              position = "auto";
              inherit scale;
            }
          ];

          bind = [
            (bindWith { locked = true; } "XF86AudioMicMute" (exec (lib.getExe toggleMic)))

            (repeating "XF86MonBrightnessDown" (exec "brightnessctl set ${step}%-"))
            (repeating "XF86MonBrightnessUp" (exec "brightnessctl set ${step}%+"))
          ];
        };
      };
  };
}
