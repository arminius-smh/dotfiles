{
  systemName,
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.cave.programs.zsh;
in
{
  options.cave = {
    programs.zsh.enable = lib.mkEnableOption "enable programs.zsh config";
  };

  config = lib.mkIf cfg.enable {
    catppuccin = {
      zsh-syntax-highlighting = {
        enable = true;
      };
    };

    programs = {
      zsh = {
        enable = true;
        syntaxHighlighting = {
          enable = true;
          styles = {
            comment = "fg=245";
          };
        };
        autosuggestion = {
          enable = true;
        };
        dotDir = "${config.xdg.configHome}/zsh";
        history = {
          path = "${config.xdg.dataHome}/zsh/history";
          size = 10000000;
          save = 10000000;
        };
        oh-my-zsh = {
          enable = true;
        };
        initContent =
          # bash
          ''
            DISABLE_MAGIC_FUNCTIONS=true

            export PATH="$HOME/dotfiles/assets/scripts:$PATH"

            export TSDK_PATH="${pkgs.typescript}/lib/node_modules/typescript/lib"
            export LIBVIRT_DEFAULT_URI="qemu:///system"

            # color --help with bat
            alias -g -- --help='--help 2>&1 | bat --paging=never --language=help --style=plain'

            # , alias for nix(nom) shell
            ,() {
              cmd="NIXPKGS_ALLOW_UNFREE=1 ${pkgs.nix-output-monitor}/bin/nom shell"
              for arg in "$@"; do
                cmd="$cmd nixpkgs#$arg"
              done

              cmd="$cmd --impure"
              eval "$cmd"
            }

            zath() {
                nohup zathura "$@" >/dev/null 2>&1 &
                disown
            }

            devenv(){
              nix flake init --template /home/armin/dotfiles/assets/devenvs#$1
            }

            vmssh() {
              ip=$(sudo virsh domifaddr "$1" | awk '/ipv4/ {split($4, a, "/"); print a[1]}')

              if [ -n "$KITTY_WINDOW_ID" ]; then
                kitten ssh armin@"$ip"
              else
                ssh armin@"$ip"
              fi
            }

            if [ -z "$NVIM" ]; then
                fastfetch
            fi
          '';

        profileExtra = lib.mkIf (systemName == "phoenix") ''
          if uwsm check may-start; then
            exec uwsm start niri-uwsm.desktop > /dev/null
          fi
        '';

        shellAliases = {
          x = "wl-copy";
          svim = "sudo -E -s nvim";
          cat = "bat --paging=never";
          rm = lib.mkIf (systemName == "phoenix" || systemName == "discovery") "gtrash put --rm-mode";
          man = "batman";
          shutdown = "shutdown --no-wall";
          reboot = "reboot --no-wall";
          nix-edit = "nix-edit.sh";
          rebuild = "rebuild.sh";
          json2nix = "nix run github:sempruijs/json2nix";
          nm2nix = ''sudo su -c "cd /etc/NetworkManager/system-connections && nix --extra-experimental-features 'nix-command flakes' run github:Janik-Haag/nm2nix | nix --extra-experimental-features 'nix-command flakes' run nixpkgs#nixfmt"'';
          s = "kitten ssh";
          start = "systemctl start";
          ustart = "systemctl --user start";
          stop = "systemctl stop";
          ustop = "systemctl --user stop";
          restart = "systemctl restart";
          urestart = "systemctl --user restart";
        };
      };
    };
  };
}
