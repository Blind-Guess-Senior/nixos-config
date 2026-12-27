{
  config,
  pkgs,
  lib,
  ...
}:

let
  vinputConfigFile = "/etc/nixos/hosts/desktop746/home/a746/voice-input/configs/config.json";

  # Workaround for nixpkgs llama-cpp-vulkan 1.2.0 missing GGML_VULKAN_SHADERC_SOURCE_DIR.
  # Replace with `pkgs.llama-cpp-vulkan` once nixpkgs passes shaderc sources properly.
  llamaCppVulkan = pkgs.callPackage "${pkgs.llama-cpp.src}/.devops/nix/package.nix" {
    useVulkan = true;
    useWebUi = false;
  };

  qwen3AsrStart = pkgs.writeShellApplication {
    name = "qwen3-asr-server-start";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      cache_root="$HOME/.cache/huggingface/hub/models--ggml-org--Qwen3-ASR-1.7B-GGUF"
      if [ -f "$cache_root/refs/main" ]; then
        rev="$(cat "$cache_root/refs/main")"
        snap="$cache_root/snapshots/$rev"
        if [ -f "$snap/Qwen3-ASR-1.7B-Q8_0.gguf" ] && [ -f "$snap/mmproj-Qwen3-ASR-1.7B-Q8_0.gguf" ]; then
          exec "${llamaCppVulkan}/bin/llama-server" \
            -m "$snap/Qwen3-ASR-1.7B-Q8_0.gguf" \
            --mmproj "$snap/mmproj-Qwen3-ASR-1.7B-Q8_0.gguf" \
            -ngl 99 \
            -np 1 \
            -c 2048 \
            --sleep-idle-seconds 300 \
            --host 127.0.0.1 \
            --port 18080
        fi
      fi

      exec "${llamaCppVulkan}/bin/llama-server" \
        -hf ggml-org/Qwen3-ASR-1.7B-GGUF:Q8_0 \
        -ngl 99 \
        -np 1 \
        -c 2048 \
        --sleep-idle-seconds 300 \
        --host 127.0.0.1 \
        --port 18080
    '';
  };

  voiceCtl = pkgs.writeShellApplication {
    name = "voice-ctl";
    runtimeInputs = [ pkgs.systemd ];
    text = ''
      action="''${1:-status}"
      case "$action" in
        on|start)
          systemctl --user start qwen3-asr-server.service vinput-daemon.service
          echo "Voice input: ON"
          ;;
        off|stop)
          systemctl --user stop vinput-daemon.service qwen3-asr-server.service
          echo "Voice input: OFF (VRAM released)"
          ;;
        toggle)
          if systemctl --user is-active --quiet qwen3-asr-server.service; then
            exec "$0" off
          else
            exec "$0" on
          fi
          ;;
        status)
          systemctl --user status --no-pager qwen3-asr-server.service vinput-daemon.service || true
          ;;
        *)
          echo "Usage: voice-ctl {on|off|toggle|status}" >&2
          exit 2
          ;;
      esac
    '';
  };
in
{
  home.packages = [
    pkgs.fcitx5-vinput-lite
    voiceCtl
  ];

  programs.fish.shellAliases = {
    "voiceon" = "voice-ctl on";
    "voiceoff" = "voice-ctl off";
    "voicetoggle" = "voice-ctl toggle";
    "voicestatus" = "voice-ctl status";
  };

  i18n.inputMethod.fcitx5 = {
    addons = [
      pkgs.fcitx5-vinput-lite
    ];

    settings.addons.vinput = {
      globalSection = {
        TriggerMode = "Both";
      };
      sections = {
        TriggerKey = {
          "0" = "Control+Alt+Shift+space";
        };
      };
    };
  };

  xdg.configFile = {
    "vinput/config.json".source = config.lib.file.mkOutOfStoreSymlink vinputConfigFile;
    "vinput/providers/openai_batch.py" = {
      source = ./scripts/openai_batch.py;
      executable = true;
    };
  };

  systemd.user.services.qwen3-asr-server = {
    Unit = {
      Description = "Local Qwen3-ASR-1.7B llama-server (Vulkan)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = lib.getExe qwen3AsrStart;
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  systemd.user.services.vinput-daemon = {
    Unit = {
      Description = "Vinput Voice Input Daemon";
      PartOf = [ "graphical-session.target" ];
      After = [
        "graphical-session.target"
        "pipewire-pulse.service"
        "qwen3-asr-server.service"
      ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.fcitx.Vinput";
      ExecStart = "${pkgs.fcitx5-vinput-lite}/bin/vinput-daemon";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
