{ pkgs }:

{
  name,
  extensions ? [ ],
  vscode ? pkgs.vscode,
}:

let
  wrappedVSCode = pkgs.vscode-with-extensions.override {
    inherit vscode;
    vscodeExtensions = extensions;
  };

  binName = vscode.meta.mainProgram or "code";
  dataDir = ''"''${XDG_DATA_HOME:-$HOME/.local/share}/vscode-envs/${name}"'';

  isolatedCode = pkgs.writeShellScriptBin "code-env" ''
    exec "${wrappedVSCode}/bin/${binName}" --user-data-dir ${dataDir} "$@"
  '';

  syncSettings = pkgs.writeShellScriptBin "code-sync" ''
    set -euo pipefail
    data_dir=${dataDir}
    env_file="$data_dir/User/settings.json"
    host_file="''${XDG_CONFIG_HOME:-$HOME/.config}/Code/User/settings.json"

    if [ ! -e "$host_file" ]; then
      echo "Host config not found: $host_file" >&2
      exit 1
    fi

    mkdir -p "$(dirname "$env_file")"
    if [ ! -e "$env_file" ]; then
      install -m 644 "$host_file" "$env_file"
      echo "Copy finished from host to: $env_file"
      exit 0
    fi

    if ${pkgs.jq}/bin/jq -e 'type == "object"' "$host_file" >/dev/null 2>&1 \
       && ${pkgs.jq}/bin/jq -e 'type == "object"' "$env_file" >/dev/null 2>&1; then
      install -m 644 "$env_file" "$env_file.bak"
      tmp="$(mktemp)"
      if [ "''${1:-}" = "--host" ]; then
        ${pkgs.jq}/bin/jq -s '.[1] * .[0]' "$host_file" "$env_file" > "$tmp"
      else
        ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$host_file" "$env_file" > "$tmp"
      fi
      mv "$tmp" "$env_file"
      echo "Merge successed（backup: $env_file.bak）。"
    else
      install -m 644 "$host_file" "./settings.host.json"
      echo "Merge failed."
      echo "Copied host config to: ./settings.host.json"
      echo "Run this command to manually merge:"
      echo "  ${binName} --diff \"$env_file\" ./settings.host.json"
    fi
  '';
in
[
  isolatedCode
  syncSettings
]
