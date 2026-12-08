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
      hyprland.hyprpaper.wallpaper = "yongqiang.jpg";
      cursor.size = 20;
    };

    includes = with den.aspects; [
      hyprland-laptop

      blueman
      obsidian
      steam
    ];
  };
}
