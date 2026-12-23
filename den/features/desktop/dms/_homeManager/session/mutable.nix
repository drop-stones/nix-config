{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.dank-material-shell;
  sessionPath = "${config.xdg.stateHome}/dms/session.json";
  declared = (pkgs.formats.json { }).generate "dms-session.json" cfg.session;

  # Merge the declared keys over the state file, like home-manager's
  # mutableSettings: declared keys win, arrays are replaced, and keys removed
  # from Nix stay in the file. Never fail: DMS must start regardless.
  mergeSession = pkgs.writeShellScript "dms-merge-session" ''
    target=${lib.escapeShellArg sessionPath}
    mkdir -p "$(dirname "$target")"
    # a leftover store symlink from the upstream module is not real state
    [[ -L "$target" ]] && rm "$target"
    current=${pkgs.writeText "empty.json" "{}"}
    [[ -s "$target" ]] && current="$target"
    tmp="$(mktemp "$target.XXXXXX")"
    if ${lib.getExe pkgs.jq} -s '.[0] * .[1]' "$current" ${declared} > "$tmp"; then
      mv "$tmp" "$target"
    else
      rm -f "$tmp"
      echo "Could not merge declared DMS session into $target; left it unchanged." >&2
    fi
    exit 0
  '';
in
{
  # The upstream module links session.json read-only into the store, but DMS
  # keeps its runtime state there (DND, wallpaper, pinned apps, volumes, ...).
  # Keep it a regular file instead and merge the declared keys right before
  # DMS starts: DMS never reloads the file on external changes and would
  # overwrite a merge done while it runs. The script embeds the declared
  # values, so changing them changes the unit and sd-switch restarts DMS.
  xdg.stateFile."dms/session.json".enable = lib.mkForce false;

  systemd.user.services.dms.Service.ExecStartPre = [ "${mergeSession}" ];
}
