# modules/gui/hyprland/keybinds/window.nix
{
  den.aspects.hyprland-window-binds = {
    homeManager =
      { lib, pkgs, ... }:
      let
        inline = lib.generators.mkLuaInline;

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
        wayland.windowManager.hyprland.settings.bind = [
          { _args = [ "SUPER + Q" (inline "hl.dsp.window.close()") ]; }

          { _args = [ "SUPER + SHIFT + H" (inline ''hl.dsp.window.move({ direction = "left" })'') ]; }
          { _args = [ "SUPER + SHIFT + L" (inline ''hl.dsp.window.move({ direction = "right" })'') ]; }
          { _args = [ "SUPER + SHIFT + K" (inline ''hl.dsp.window.move({ direction = "up" })'') ]; }
          { _args = [ "SUPER + SHIFT + J" (inline ''hl.dsp.window.move({ direction = "down" })'') ]; }

          # Screen mode
          {
            _args = [
              "SUPER + F"
              (inline ''hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'')
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + F"
              (inline ''hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })'')
            ];
          }
          { _args = [ "SUPER + G" (inline ''hl.dsp.window.float({ action = "toggle" })'') ]; }

          # ALT + TAB cycles windows, and raises the chosen one on release
          { _args = [ "ALT + TAB" (inline "hl.dsp.window.cycle_next()") ]; }
          { _args = [ "ALT + TAB" (inline "hl.dsp.window.bring_to_top()") { release = true; } ]; }

          {
            _args = [
              "SUPER + SHIFT + P"
              (inline ''hl.dsp.exec_cmd("${toggleMirror}/bin/toggle-mirror")'')
            ];
          }
        ];

        home.packages = [ toggleMirror ];
      };
  };
}
