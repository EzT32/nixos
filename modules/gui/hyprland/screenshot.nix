# modules/gui/hyprland/screenshot.nix
{ inputs, ... }:
let
  inherit (inputs.self.lib.hypr) bind exec;
in
{
  den.aspects.hyprland-screenshot.homeManager =
    { pkgs, ... }:
    let
      file = "~/Pictures/screenshot-$(date +'%Y-%m-%d-%H%M%S').png";
    in
    {
      home.packages = with pkgs; [
        grim
        slurp
        swappy
      ];

      wayland.windowManager.hyprland.settings.bind = [
        (bind "Print" (exec "grim ${file}"))
        (bind "SHIFT + Print" (exec ''grim -g "$(slurp)" ${file}''))
        (bind "SUPER + SHIFT + S" (exec ''grim -g "$(slurp)" - | swappy -f -''))
      ];
    };
}
