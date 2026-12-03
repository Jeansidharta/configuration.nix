{ config, lib, ... }:
{
  networking = {
    hosts = {
      "fd00::1" = [ ];
    };
    networkmanager.ensureProfiles = lib.mkIf (config.networking.networkmanager.enable) {
      environmentFiles = [ config.age.secrets.wg-sidharta-key.path ];
      secrets.entries = [
        {
          file = config.age.secrets.wg-sidharta-key.path;
          key = "private-key";
          matchId = "wg-sidharta";
          matchSetting = "wireguard";
          matchType = "wireguard";
        }
      ];
      profiles.wg-sidharta = {
        connection = {
          id = "wg-sidharta";
          type = "wireguard";
          interface-name = "wg-sidharta";
        };
        wireguard = {
          # private-key-flags = 1; # Use secret from agent
          private-key = "$WG_SIDHARTA_KEY";
        };
        "wireguard-peer.G5/hhnxXikvjEOlYMQq6pSNFBt+7UjsUN8fLooittX4=" = {
          endpoint = "136.248.79.45";
          allowed-ips = "fd00::1/64,10.111.0.0/24";
        };
        ipv4 = {
          method = "manual";
        };
        ipv6 = {
          addr-gen-mode = "default";
          method = "manual";
        };
      };
    };
    wireguard = {
      useNetworkd = true;
      interfaces = {
        wg-sidharta = {
          peers = [
            {
              allowedIPs = [
                "fd00::1/64"
                "10.111.0.0/24"
              ];
              endpoint = "136.248.79.45:51820";
              publicKey = "G5/hhnxXikvjEOlYMQq6pSNFBt+7UjsUN8fLooittX4=";
              persistentKeepalive = 30;
            }
          ];
          privateKeyFile = config.age.secrets.wg-sidharta-key.path;
        };
      };
    };
  };
}