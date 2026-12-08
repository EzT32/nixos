# modules/gui/hyprland/laptop.nix
{ inputs, ... }:
let
  inherit (inputs.self.lib.hypr) bind bindWith exec;
in
{
  den.aspects.hyprland-laptop = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.brightnessctl ];
        environment.sessionVariables.GDK_SCALE = "1.5";
      };

    provides.to-users = {
      homeManager =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.hyprland.binds.laptop;
          step = toString cfg.brightnessStep;
          repeating = bindWith { repeating = true; };

          updateMicLed = pkgs.writeShellScript "update-mic-led" ''
            micStatus=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -c MUTED)
            brightnessctl -d platform::micmute set "$micStatus" > /dev/null
          '';

          toggleMic = pkgs.writeShellScript "toggle-mic" ''
            wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
            ${updateMicLed}
          '';

          toggleMirror = pkgs.writeShellApplication {
            name = "toggle-mirror";
            runtimeInputs = [
              pkgs.jq
              pkgs.libnotify
            ];
            # `hyprctl keyword` doesn't work with a Lua config, so this uses `hyprctl eval`.
            text = ''
              MAIN="eDP-1"

              mapfile -t externals < <(hyprctl monitors all -j | jq -r --arg main "$MAIN" \
                '.[] | select(.name != $main) | .name')

              if [ "''${#externals[@]}" -eq 0 ]; then
                notify-send "No external monitor connected"
                exit 1
              fi

              PROJECTOR="''${externals[0]}"

              current=$(hyprctl monitors all -j | jq -r --arg p "$PROJECTOR" \
                '.[] | select(.name==$p) | .mirrorOf')

              if [ "$current" = "none" ] || [ -z "$current" ]; then
                hyprctl eval "hl.monitor({ output = \"$PROJECTOR\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$MAIN\" })"
                notify-send "Mirroring on" "$MAIN -> $PROJECTOR"
              else
                hyprctl eval "hl.monitor({ output = \"$PROJECTOR\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"\" })"
                notify-send "Mirroring off" "$PROJECTOR extended"
              fi
            '';
          };
        in
        {
          options.hyprland.binds.laptop.brightnessStep = lib.mkOption {
            type = lib.types.int;
            default = 10;
            description = "Percentage change in brightness";
            example = 10;
          };

          config = {
            home.packages = [ toggleMirror ];

            wayland.windowManager.hyprland.settings.monitor = [
              {
                output = "eDP-1";
                mode = "preferred";
                position = "auto";
                scale = 1.5;
              }
            ];

            wayland.windowManager.hyprland.settings.bind = [
              (bindWith { locked = true; } "XF86AudioMicMute" (exec "${toggleMic}"))

              (repeating "XF86MonBrightnessDown" (exec "brightnessctl set ${step}%-"))
              (repeating "XF86MonBrightnessUp" (exec "brightnessctl set ${step}%+"))

              (bind "SUPER + SHIFT + P" (exec "${lib.getExe toggleMirror}"))
            ];
          };
        };
    };
  };
}
