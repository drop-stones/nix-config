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
  empty = pkgs.writeText "empty.json" "{}";
in
{
  # The upstream module links session.json read-only into the store, but DMS
  # keeps its runtime state there (DND, wallpaper, pinned apps, volumes, ...).
  # Keep it a regular file and merge the declared keys over it on activation,
  # like home-manager's mutableSettings: declared keys win, arrays are
  # replaced, and keys removed from Nix stay in the file. DMS watches the
  # file and reloads it.
  xdg.stateFile."dms/session.json".enable = lib.mkForce false;

  home.activation.dmsSession = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    target=${lib.escapeShellArg sessionPath}
    if [[ ! -v DRY_RUN ]]; then
      mkdir -p "$(dirname "$target")"
      # a leftover store symlink from the upstream module is not real state
      [[ -L "$target" ]] && rm "$target"
      current=${empty}
      [[ -s "$target" ]] && current="$target"
      tmp="$(mktemp "$target.XXXXXX")"
      if ${lib.getExe pkgs.jq} -s '.[0] * .[1]' "$current" ${declared} > "$tmp"; then
        mv "$tmp" "$target"
      else
        # don't fail the whole activation over a corrupt state file
        rm -f "$tmp"
        warnEcho "Could not merge declared DMS session into $target; left it unchanged."
      fi
    fi
  '';
}
