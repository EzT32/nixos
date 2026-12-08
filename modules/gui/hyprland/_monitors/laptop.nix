# modules/gui/hyprland/monitors/laptop.nix
{
  den.aspects.hyprland-laptop-monitors = {
    provides.to-users = {
      homeManager = {
        wayland.windowManager.hyprland.settings.monitor = [
          {
            output = "eDP-1";
            mode = "preferred";
            position = "auto";
            scale = 1.5;
          }
        ];
      };
    };

    nixos = {
      environment.sessionVariables.GDK_SCALE = "1.5";
    };
  };
}
