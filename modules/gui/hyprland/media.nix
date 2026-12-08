# modules/gui/hyprland/media.nix
{ inputs, ... }:
let
  inherit (inputs.self.lib.hypr) bindWith exec;
in
{
  den.aspects.hyprland-media = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.playerctl ];
      };

    homeManager =
      { config, lib, ... }:
      let
        cfg = config.hyprland.media;
        setVolume = "wpctl set-volume -l ${toString cfg.maxVolume} @DEFAULT_AUDIO_SINK@";
        step = toString cfg.volumeStep;

        locked = bindWith { locked = true; };
        lockedRepeat = bindWith {
          locked = true;
          repeating = true;
        };
      in
      {
        options.hyprland.media = {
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

        config.wayland.windowManager.hyprland.settings.bind = [
          (locked "XF86AudioPlay" (exec "playerctl play-pause"))
          (locked "XF86AudioPrev" (exec "playerctl previous"))
          (locked "XF86AudioNext" (exec "playerctl next"))
          (locked "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
          (lockedRepeat "XF86AudioRaiseVolume" (exec "${setVolume} ${step}%+"))
          (lockedRepeat "XF86AudioLowerVolume" (exec "${setVolume} ${step}%-"))
        ];
      };
  };
}
