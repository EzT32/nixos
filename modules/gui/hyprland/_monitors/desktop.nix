# modules/gui/hyprland/monitors/desktop.nix
{
  den.aspects.hyprland-desktop-monitors = {
    provides.to-users = {
      homeManager = {
        wayland.windowManager.hyprland.settings.monitor = [
          {
            output = "DP-1";
            mode = "2560x1440@240";
            position = "0x0";
            scale = 1;
          }
          {
            output = "DP-2";
            mode = "2560x1440@240";
            position = "2560x0";
            scale = 1;
          }
        ];
      };
    };
  };
}
