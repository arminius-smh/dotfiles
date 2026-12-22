{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.cave.programs.appimage;
in
{
  options.cave = {
    programs.appimage.enable = lib.mkEnableOption "enable programs.appimage config";
  };

  config = lib.mkIf cfg.enable {
    programs = {
      appimage = {
        enable = true;
        # binfmt = true; # doesnt work with dwarfs:
        # This is not the real AppImage payload, this is a DwarFS AppImage, please use dwarfs to mount it instead
        package = pkgs.appimage-run.override {
          extraPkgs = pkgs: [
            pkgs.libepoxy
            pkgs.zstd
            pkgs.squashfsTools
            pkgs.libgpg-error
          ];
        };
      };
    };
  };
}
