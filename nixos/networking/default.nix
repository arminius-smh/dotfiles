{
  config,
  lib,
  systemName,
  ...
}:
let
  cfg = config.cave.networking;
in
{
  options.cave = {
    networking.enable = lib.mkEnableOption "enable networking config";
  };

  config = lib.mkIf cfg.enable {
    networking = {
      interfaces = {
        enp11s0 = lib.mkIf (systemName == "phoenix") {
          wakeOnLan = {
            enable = true;
          };
        };
      };
      firewall = {
        enable = if (systemName == "discovery") then true else false;

        # NOTE:
        # syncthing = 22000tcp/udp
        # syncthing discovery = 21027udp
        # localsend = 53317tcp/udp
        # ausweisapp = 24727udp
        # mdns = 5353udp
        allowedTCPPorts = [
          22000
          53317
        ];
        allowedUDPPorts = [
          22000
          21027
          53317
          24727
          5353
        ];
      };
      hostName = systemName;
      hostId = lib.mkIf (systemName == "keldon") "235f276f";
      networkmanager = {
        enable = true;
        settings = {
          connection = lib.mkIf (systemName == "keldon") {
            "ipv6.addr-gen-mode" = "eui64";
            "ipv6.token" = "::36";
          };
        };

        wifi = {
          backend = "wpa_supplicant";
          scanRandMacAddress = false;
        };
      };
    };
  };
}
