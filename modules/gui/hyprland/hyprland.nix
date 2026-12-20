# modules/gui/hyprland/hyprland.nix
{ den, ... }:
{
  den.aspects.hyprland = {
    includes = [
      den.aspects.hyprland-binds
      den.aspects.hyprland-media
      den.aspects.hyprland-screenshot
      den.aspects.hyprpaper
      den.aspects.hyprsunset
    ];

    nixos = {
      programs.hyprland = {
        enable = true;
        withUWSM = true;
      };

      environment.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        QT_SCALE_FACTOR = "1";
      };
    };

    homeManager =
      { config, lib, ... }:
      {
        options.hyprland.sensitivity = lib.mkOption {
          type = lib.types.float;
          default = 0.0;
          description = "Hyprland sensitivity (supports negative numbers).";
          example = -0.5;
        };

        config.wayland.windowManager.hyprland = {
          enable = true;
          systemd.enable = false;

          settings = {
            config = {
              xwayland.force_zero_scaling = true;

              misc = {
                disable_hyprland_logo = true;
                disable_splash_rendering = true;
                force_default_wallpaper = 0;
                background_color = "rgb(282828)";
                mouse_move_focuses_monitor = false;
              };

              general = {
                gaps_in = 2;
                gaps_out = 4;
              };

              input = {
                kb_layout = "no";
                sensitivity = config.hyprland.sensitivity;
                follow_mouse = 2;

                touchpad = {
                  natural_scroll = true;
                  disable_while_typing = false;
                };
              };
            };

            window_rule = [
              {
                match.float = true;
                match.xwayland = false;
                center = true;
              }
            ];
          };
        };
      };
  };
}
