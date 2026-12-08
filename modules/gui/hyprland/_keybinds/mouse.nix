# modules/gui/hyprland/keybinds/mouse.nix
{
  den.aspects.hyprland-mouse-binds = {
    homeManager =
      { lib, ... }:
      let
        inline = lib.generators.mkLuaInline;
      in
      {
        wayland.windowManager.hyprland.settings.bind = [
          # Move / resize windows with SUPER + left / right mouse button
          { _args = [ "SUPER + mouse:272" (inline "hl.dsp.window.drag()") { mouse = true; } ]; }
          { _args = [ "SUPER + mouse:273" (inline "hl.dsp.window.resize()") { mouse = true; } ]; }
        ];
      };
  };
}
