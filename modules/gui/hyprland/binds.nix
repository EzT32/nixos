# modules/gui/hyprland/binds.nix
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
  den.aspects.hyprland-binds.homeManager =
    { lib, ... }:
    let
      directions = {
        H = "left";
        J = "down";
        K = "up";
        L = "right";
      };
      forDirections = f: lib.concatLists (lib.mapAttrsToList f directions);
    in
    {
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
      ];
    };
}
