# modules/gui/hyprland/keybinds/media.nix
{
  den.aspects.hyprland-media-binds = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.hyprland.binds.media;
        inline = lib.generators.mkLuaInline;

        screenshotFile = "~/Pictures/screenshot-$(date +'%Y-%m-%d-%H%M%S').png";
        setVolume = "wpctl set-volume -l ${toString cfg.maxVolume} @DEFAULT_AUDIO_SINK@";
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
          # [[ ... ]] is a Lua string that needs no escaping, for commands containing quotes.
          wayland.windowManager.hyprland.settings.bind = [
            # Screenshots
            { _args = [ "Print" (inline ''hl.dsp.exec_cmd([[grim ${screenshotFile}]])'') ]; }
            {
              _args = [
                "SHIFT + Print"
                (inline ''hl.dsp.exec_cmd([[grim -g "$(slurp)" ${screenshotFile}]])'')
              ];
            }
            # Select a region, take a screenshot, and open in swappy for annotation
            {
              _args = [
                "SUPER + SHIFT + S"
                (inline ''hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]])'')
              ];
            }

            # Media keys (also on the lock screen)
            {
              _args = [
                "XF86AudioPlay"
                (inline ''hl.dsp.exec_cmd("playerctl play-pause")'')
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioPrev"
                (inline ''hl.dsp.exec_cmd("playerctl previous")'')
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioNext"
                (inline ''hl.dsp.exec_cmd("playerctl next")'')
                { locked = true; }
              ];
            }
            {
              _args = [
                "XF86AudioMute"
                (inline ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'')
                { locked = true; }
              ];
            }

            # Volume (also on the lock screen, repeats while held)
            {
              _args = [
                "XF86AudioRaiseVolume"
                (inline ''hl.dsp.exec_cmd("${setVolume} ${toString cfg.volumeStep}%+")'')
                {
                  locked = true;
                  repeating = true;
                }
              ];
            }
            {
              _args = [
                "XF86AudioLowerVolume"
                (inline ''hl.dsp.exec_cmd("${setVolume} ${toString cfg.volumeStep}%-")'')
                {
                  locked = true;
                  repeating = true;
                }
              ];
            }
          ];

          home.packages = with pkgs; [
            grim
            slurp
            swappy
          ];
        };
      };

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          playerctl
        ];
      };
  };
}
