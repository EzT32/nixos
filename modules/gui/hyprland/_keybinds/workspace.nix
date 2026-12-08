# modules/gui/hyprland/keybinds/workspace.nix
{
  den.aspects.hyprland-workspace-binds = {
    homeManager =
      { lib, ... }:
      let
        inline = lib.generators.mkLuaInline;

        # SUPER + 1..0         -> go to workspace 1..10
        # SUPER + SHIFT + 1..0 -> move focused window to workspace 1..10
        workspaceBinds = lib.concatMap (
          i:
          let
            key = toString (lib.mod i 10); # workspace 10 is on key 0
            ws = toString i;
          in
          [
            { _args = [ "SUPER + ${key}" (inline ''hl.dsp.focus({ workspace = "${ws}" })'') ]; }
            { _args = [ "SUPER + SHIFT + ${key}" (inline ''hl.dsp.window.move({ workspace = "${ws}" })'') ]; }
          ]
        ) (lib.range 1 10);
      in
      {
        wayland.windowManager.hyprland.settings.bind = workspaceBinds ++ [
          # Move current workspace to the monitor in that direction
          { _args = [ "ALT + SHIFT + H" (inline ''hl.dsp.workspace.move({ monitor = "l" })'') ]; }
          { _args = [ "ALT + SHIFT + J" (inline ''hl.dsp.workspace.move({ monitor = "d" })'') ]; }
          { _args = [ "ALT + SHIFT + K" (inline ''hl.dsp.workspace.move({ monitor = "u" })'') ]; }
          { _args = [ "ALT + SHIFT + L" (inline ''hl.dsp.workspace.move({ monitor = "r" })'') ]; }
        ];
      };
  };
}
