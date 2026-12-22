{ config, lib, ... }:
let
  inherit (config.my.wsl) windowsExes;
  binDir = "${config.xdg.dataHome}/windows-exes/bin";
  names = lib.escapeShellArgs windowsExes;
in
{
  options.my.wsl.windowsExes = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [
      "op"
      "cmd.exe"
    ];
    description = ''
      Windows executables to put on PATH under these names, for every process
      (not only fish). Each is looked up with where.exe on the Windows PATH,
      without a trailing `.exe`, at switch time, so no Windows path is
      hard-coded here.
    '';
  };

  config = {
    my.wsl.windowsExes = [
      "btm"
      "cmd"
      "cmd.exe"
      "explorer"
      "op"
      "op-ssh-sign-wsl.exe"
      "powershell"
      "powershell.exe"
      "pwsh"
      "pwsh.exe"
      "wsl"
    ];

    home.sessionPath = [ binDir ];

    # Resolving needs Windows interop, which may be missing (e.g. early in
    # boot). Then the previous link is kept rather than removed.
    home.activation.windowsExes = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      dir=${lib.escapeShellArg binDir}
      names=(${names})
      run mkdir -p "$dir"

      # Remove links whose names are no longer listed
      for link in "$dir"/*; do
        [ -L "$link" ] || continue
        listed=
        for name in "''${names[@]}"; do
          [ "$name" = "$(basename "$link")" ] && listed=1
        done
        [ -n "$listed" ] || run rm "$link"
      done

      for name in "''${names[@]}"; do
        # cd: Windows tools warn when started from a Linux (UNC) directory
        win=$(cd /mnt/c && /mnt/c/Windows/System32/where.exe "''${name%.exe}" 2>/dev/null | head -n 1 | tr -d '\r') || true
        if [ -z "$win" ]; then
          warnEcho "windows-exes: '$name' not found on the Windows PATH; keeping any existing link"
          continue
        fi
        run ln -sfn "$(/bin/wslpath -u "$win")" "$dir/$name"
      done
    '';
  };
}
