# modules/gui/hyprland/keybinds/launcher.nix
{
  den.aspects.hyprland-launcher-binds = {
    homeManager =
      { lib, ... }:
      let
        inline = lib.generators.mkLuaInline;
      in
      {
        wayland.windowManager.hyprland.settings.bind = [
          { _args = [ "SUPER + T" (inline ''hl.dsp.exec_cmd("kitty")'') ]; }
          { _args = [ "SUPER + SHIFT + B" (inline ''hl.dsp.exec_cmd("firefox")'') ]; }

          # Tap SUPER to open/close rofi (fires on release)
          {
            _args = [
              "SUPER + SUPER_L"
              (inline ''hl.dsp.exec_cmd("kill $(pidof rofi) || rofi -show drun")'')
              { release = true; }
            ];
          }
        ];
      };
  };
}
