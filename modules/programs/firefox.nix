# modules/programs/firefox.nix
{
  den.aspects.firefox.homeManager =
    let
      amo = slug: "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
      addon = slug: {
        install_url = amo slug;
        installation_mode = "force_installed";
      };
    in
    {
      programs.firefox = {
        enable = true;

        policies = {
          ExtensionSettings = {
            "firefox@ghostery.com" = addon "ghostery";
            "addon@darkreader.org" = addon "darkreader";
            "{6c00218c-707a-4977-84cf-36df1cef310f}" = addon "port-authority";
            "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" = addon "return-youtube-dislikes";
            "helloyanis@ageverif-bypass" = addon "age-verification-bypass";
            "sponsorBlocker@ajay.app" = addon "sponsorblock";
            "proton-theme@mozilla.org" = addon "firefox-proton";
            "{57e8684d-5ae8-47d6-93c9-f870ef0e40a3}" = addon "volume-control-boost-volume";
          };
        };

        profiles.default.settings = {
          "media.default_volume" = "0.5";
          "extensions.activeThemeID" = "proton-theme@mozilla.org";
        };
      };
    };
}
