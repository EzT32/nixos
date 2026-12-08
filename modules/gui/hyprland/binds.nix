# modules/gui/hyprland/binds.nix

# Keybinds shared by every host. Host-specific binds live in <host>.nix.
{ inputs, ... }:
let
  inherit (inputs.self.lib.hypr)
    bind
    bindWith
    dsp
    exec
    ;
in
{
  den.aspects.hyprland-binds = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.playerctl ];
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.hyprland.binds.media;

        directions = {
          H = "left";
          J = "down";
          K = "up";
          L = "right";
        };
        forDirections = f: lib.concatLists (lib.mapAttrsToList f directions);

        screenshotFile = "~/Pictures/screenshot-$(date +'%Y-%m-%d-%H%M%S').png";
        setVolume = "wpctl set-volume -l ${toString cfg.maxVolume} @DEFAULT_AUDIO_SINK@";
        volumeStep = toString cfg.volumeStep;

        locked = bindWith { locked = true; };
        lockedRepeat = bindWith {
          locked = true;
          repeating = true;
        };
      in
      {
        options.hyprland.binds.media = {
          volumeStep = lib.mkOption {
            type = lib.types.int;
            default = 5;
            description = "Percentage change in volume";
            example = 5;
          };

          maxVolume = lib.mkOption {
            type = lib.types.float;
            default = 1.0;
            description = "Max volume level";
            example = 1.0;
          };
        };

        config = {
          home.packages = with pkgs; [
            grim
            slurp
            swappy
          ];

          wayland.windowManager.hyprland.settings.bind = lib.concatLists [
            # Launchers
            [
              (bind "SUPER + T" (exec "kitty"))
              (bind "SUPER + SHIFT + B" (exec "firefox"))
              # Tap SUPER to open/close rofi (fires on release)
              (bindWith { release = true; } "SUPER + SUPER_L" (exec "kill $(pidof rofi) || rofi -show drun"))
            ]

            # Windows
            [
              (bind "SUPER + Q" (dsp "window.close" { }))
              (bind "SUPER + F" (
                dsp "window.fullscreen" {
                  mode = "maximized";
                  action = "toggle";
                }
              ))
              (bind "SUPER + SHIFT + F" (
                dsp "window.fullscreen" {
                  mode = "fullscreen";
                  action = "toggle";
                }
              ))
              (bind "SUPER + G" (dsp "window.float" { action = "toggle"; }))

              (bind "ALT + TAB" (dsp "window.cycle_next" { }))
              (bindWith { release = true; } "ALT + TAB" (dsp "window.bring_to_top" { }))

              (bindWith { mouse = true; } "SUPER + mouse:272" (dsp "window.drag" { }))
              (bindWith { mouse = true; } "SUPER + mouse:273" (dsp "window.resize" { }))
            ]

            (forDirections (
              key: direction: [
                (bind "SUPER + SHIFT + ${key}" (dsp "window.move" { inherit direction; }))
                (bind "ALT + SHIFT + ${key}" (dsp "workspace.move" { monitor = builtins.substring 0 1 direction; }))
              ]
            ))

            # Workspaces
            (lib.concatMap (
              i:
              let
                key = toString (lib.mod i 10);
                workspace = toString i;
              in
              [
                (bind "SUPER + ${key}" (dsp "focus" { inherit workspace; }))
                (bind "SUPER + SHIFT + ${key}" (dsp "window.move" { inherit workspace; }))
              ]
            ) (lib.range 1 10))

            # Screenshots
            [
              (bind "Print" (exec "grim ${screenshotFile}"))
              (bind "SHIFT + Print" (exec ''grim -g "$(slurp)" ${screenshotFile}''))
              (bind "SUPER + SHIFT + S" (exec ''grim -g "$(slurp)" - | swappy -f -''))
            ]

            # Media
            [
              (locked "XF86AudioPlay" (exec "playerctl play-pause"))
              (locked "XF86AudioPrev" (exec "playerctl previous"))
              (locked "XF86AudioNext" (exec "playerctl next"))
              (locked "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
              (lockedRepeat "XF86AudioRaiseVolume" (exec "${setVolume} ${volumeStep}%+"))
              (lockedRepeat "XF86AudioLowerVolume" (exec "${setVolume} ${volumeStep}%-"))
            ]
          ];
        };
      };
  };
}
