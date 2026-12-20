# modules/hosts/laptop/configuration.nix
{ den, inputs, ... }:
{
  den.aspects.laptop = {
    nixos = {
      networking.hostName = "laptop";
      imports = [
        ./_hardware-configuration.nix
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-e14-amd
      ];
    };

    homeManager = {
      cursor.size = 20;
      hyprland.hyprpaper.wallpaper = "grid.png";
    };

    includes = with den.aspects; [
      hyprland-laptop

      blueman
      obsidian
      steam
    ];
  };
}
