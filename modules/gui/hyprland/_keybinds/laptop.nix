# modules/gui/hyprland/keybinds/laptop.nix
{
  den.aspects.hyprland-laptop-binds = {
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
          inline = lib.generators.mkLuaInline;
          step = toString cfg.brightnessStep;

          updateMicLed = pkgs.writeShellScript "update-mic-led" ''
            micStatus=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -c MUTED)
            brightnessctl -d platform::micmute set "$micStatus" > /dev/null
          '';

          toggleMic = pkgs.writeShellScript "toggle-mic" ''
            wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
            ${updateMicLed}
          '';
        in
        {
          options.hyprland.binds.laptop.brightnessStep = lib.mkOption {
            type = lib.types.int;
            default = 10;
            description = "Percentage change in brightness";
            example = 10;
          };

          config = {
            wayland.windowManager.hyprland.settings.bind = [
              # Mic mute (also on the lock screen)
              {
                _args = [
                  "XF86AudioMicMute"
                  (inline ''hl.dsp.exec_cmd("${toggleMic}")'')
                  { locked = true; }
                ];
              }

              # Brightness (repeats while held)
              {
                _args = [
                  "XF86MonBrightnessDown"
                  (inline ''hl.dsp.exec_cmd("brightnessctl set ${step}%-")'')
                  { repeating = true; }
                ];
              }
              {
                _args = [
                  "XF86MonBrightnessUp"
                  (inline ''hl.dsp.exec_cmd("brightnessctl set ${step}%+")'')
                  { repeating = true; }
                ];
              }
            ];
          };
        };
    };

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [ brightnessctl ];
      };
  };
}
