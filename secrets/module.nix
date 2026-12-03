{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
let
  forHost = hostname: data: if (config.networking.hostName == hostname) then data else { };

  forBasalt = forHost "basalt";
  forObsidian = forHost "obsidian";
  forGraphite = forHost "graphite";
  forVivianite = forHost "vivianite";
  forFixie = forHost "fixie";
  forCalcite = forHost "calcite";
in
{
  imports = [ inputs.agenix.nixosModules.default ];
  environment.systemPackages = with pkgs; [
    agenix
  ];
  nix.extraOptions = ''
    !include ${config.age.secrets.nix-github-token.path}
    allow-import-from-derivation = true
  '';
  nixpkgs.overlays = [
    (config.lib.overlay-helpers.overlay-flake "agenix")
  ];
  age.secrets = {
    nix-github-token = {
      file = ./nix-github-token.age;
      owner = "sidharta";
    };
    coffee-psk = {
      file = ./coffee-psk.age;
      owner = "sidharta";
    };
    lsbots-imap-password = {
      file = ./lsbots-imap-password.age;
      owner = "sidharta";
    };
    gmail-imap-password = {
      file = ./gmail-imap-password.age;
      owner = "sidharta";
    };
    wifi = {
      file = ./wifi.age;
      owner = lib.mkIf (
        config.networking.hostName == "basalt" || config.networking.hostName == "obsidian"
      ) "wpa_supplicant";
    };
    weron-base-password = {
      file = ./weron-base-password.age;
    };
    weron-base-key = {
      file = ./weron-base-key.age;
    };
  }
  // (forBasalt {
    netlify-ddns = {
      file = ./netlify-ddns.age;
      owner = "sidharta";
    };
    wg-lsbots-key = {
      file = ./wg-lsbots-key-basalt.age;
    };
  })
  // (forObsidian {
    wg-lsbots-key = {
      file = ./wg-lsbots-key-obsidian.age;
    };
    wg-sidharta-key = {
      file = ./wg-sidharta-key-obsidian.age;
    };
  })
  // (forCalcite {
    wg-sidharta-key = {
      file = ./wg-sidharta-key-calcite.age;
    };
  })
  // (forGraphite {
    wg-lsbots-key = {
      file = ./wg-lsbots-key-graphite.age;
    };
  });
}
