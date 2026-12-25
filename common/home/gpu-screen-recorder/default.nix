{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.custom.gpu-screen-recorder;
  gsrPkg = pkgs.gpu-screen-recorder;

  gsrStart = pkgs.writeShellApplication {
    name = "gsr-replay-start";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      conf="$HOME/.config/gpu-screen-recorder/replay.conf"
      OUTPUT_DIR="$HOME/Videos/Replays"
      ARGS=()
      # shellcheck source=/dev/null
      [ -f "$conf" ] && source "$conf"

      mkdir -p "$OUTPUT_DIR"
      exec "${lib.getExe gsrPkg}" \
        -v no \
        -w "$1" \
        "''${ARGS[@]}" \
        -ipc "$XDG_RUNTIME_DIR/gsr-replay/ipc.sock" \
        -o "$OUTPUT_DIR"
    '';
  };

  gsrToggle = pkgs.writeShellApplication {
    name = "gsr-replay-toggle";
    runtimeInputs = [ pkgs.systemd ];
    text = ''
      if [ -n "$(systemctl --user list-units --state=active --plain --no-legend 'gsr-replay@*.service')" ]; then
        systemctl --user stop 'gsr-replay@*.service'
      else
        conf="$HOME/.config/gpu-screen-recorder/replay.conf"
        DEFAULT_TARGET="screen"
        # shellcheck source=/dev/null
        [ -f "$conf" ] && source "$conf"

        target="''${1:-$DEFAULT_TARGET}"
        systemctl --user start "gsr-replay@$target.service"
      fi
    '';
  };

  gsrSave = pkgs.writeShellApplication {
    name = "gsr-replay-save";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.libnotify
      gsrPkg
    ];
    text = ''
      sock="$XDG_RUNTIME_DIR/gsr-replay/ipc.sock"
      [ -S "$sock" ] || exit 0

      file=$(gsr-cli -ipc "$sock" save-replay)
      notify-send -a "GPU Screen Recorder" -u low "Replay 已保存" "$(basename "$file")"
    '';
  };
in
{
  options.custom.gpu-screen-recorder = {
    configFile = lib.mkOption {
      type = lib.types.str;
      default = "/etc/nixos/common/home/gpu-screen-recorder/configs/replay.conf";
      description = "Path to replay.conf symlinked to ~/.config/gpu-screen-recorder/replay.conf.";
    };
  };

  config = {
    home.packages = [
      gsrToggle
      gsrSave
    ];

    xdg.configFile."gpu-screen-recorder/replay.conf".source =
      config.lib.file.mkOutOfStoreSymlink cfg.configFile;

    systemd.user.services."gsr-replay@" = {
      Unit = {
        Description = "GPU Screen Recorder Replay Buffer (%i)";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        RuntimeDirectory = "gsr-replay";
        ExecStart = "${lib.getExe gsrStart} %i";
        KillSignal = "SIGINT";
        KillMode = "mixed";
      };
    };
  };
}
