{
  config,
  lib,
  ...
}:
let
  cfg = config.cave.services.nfs;
in
{
  options.cave = {
    services.nfs.enable = lib.mkEnableOption "enable services.nfs config";
  };

  config = lib.mkIf cfg.enable {
    services.nfs.server = {
      enable = true;
      exports = ''
        /tank/users/lina 192.168.178.0/24(rw,sync,no_subtree_check)
        /tank/users/armin 192.168.178.0/24(rw,sync,no_subtree_check)
        /tank/media/emulation 192.168.178.0/24(rw,sync,no_subtree_check)
      '';
    };
  };
}
