# modules/hosts/desktop/configuration.nix
{ den, ... }:
{
  den.aspects.desktop = {
    nixos = { ... }: {
      networking.hostName = "desktop";
      imports = [ ./_hardware-configuration.nix ];

      powerManagement.cpuFreqGovernor = "performance";
      boot.kernelParams = [ "mitigations=off" ];
    };

    homeManager = {
      hyprland.hyprpaper.wallpaper = "waves.png";
    };

    includes = with den.aspects; [
      hyprland-desktop
      wooting
      steam
      lact
      prismlauncher
      syncplay
    ];
  };
}
