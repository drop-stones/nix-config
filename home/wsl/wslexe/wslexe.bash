# wslexe: run Windows executables from WSL under Linux command names.
#
# Every managed command is a symlink to this script; it dispatches on the
# name it was called by. Called as `wslexe` itself, it is the helper CLI.
# `wslexe_config` (prepended by Nix) sets, for a command name:
#   mode   always | fs   (fs: Windows exe only under /mnt/[a-z]/)
#   extra  arguments added when the Windows exe runs
#   reads  1 if the tool reads stdin whenever it is a pipe

self_dir=${0%/*}
cache_dir=${XDG_STATE_HOME:-$HOME/.local/state}/wslexe

# Windows exe name for a command: `git` -> `git.exe`, `cmd.exe` -> `cmd.exe`
exe_name() {
  case $1 in
    *.exe) printf '%s\n' "$1" ;;
    *) printf '%s.exe\n' "$1" ;;
  esac
}

# Find $1 in PATH, skipping our own directory
path_lookup() {
  local dir IFS=:
  for dir in $PATH; do
    [ "$dir" = "$self_dir" ] && continue
    if [ -f "$dir/$1" ] && [ -x "$dir/$1" ]; then
      printf '%s\n' "$dir/$1"
      return 0
    fi
  done
  return 1
}

# Resolve a Windows exe with where.exe and cache it as a symlink
resolve_windows() {
  local win
  # cd: Windows tools warn when started from a Linux (UNC) directory
  win=$(cd /mnt/c && /mnt/c/Windows/System32/where.exe "${1%.exe}" 2>/dev/null </dev/null) || return 1
  win=${win%%$'\r'*}
  [ -n "$win" ] || return 1
  win=$(/bin/wslpath -u "$win") || return 1
  mkdir -p "$cache_dir"
  ln -sfn "$win" "$cache_dir/$1"
  printf '%s\n' "$win"
}

# Windows exe path: PATH first (directories added by direnv etc.), then the
# cache, then where.exe (which refills the cache)
find_windows() {
  path_lookup "$1" && return 0
  if [ -x "$cache_dir/$1" ]; then
    printf '%s\n' "$cache_dir/$1"
    return 0
  fi
  resolve_windows "$1"
}

on_windows_fs() {
  case "$PWD/" in
    /mnt/[a-z]/*) return 0 ;;
  esac
  return 1
}

# True when stdin carries data (a pipe, file or socket), not a terminal or
# /dev/null
stdin_has_data() {
  [ -p /dev/stdin ] || [ -f /dev/stdin ] || [ -S /dev/stdin ]
}

# True when this process is not in the terminal's foreground process group
in_background() {
  local stat fields
  stat=$(</proc/$$/stat) || return 1
  # Fields after "(comm) ": state ppid pgrp session tty_nr tpgid ...
  read -r -a fields <<<"${stat##*) }"
  [ "${fields[2]}" != "${fields[5]}" ]
}

# Decide what runs for command $1 here. Sets `target` and `use_windows`.
decide() {
  local name=$1 exe
  wslexe_config "$name" || return 2
  exe=$(exe_name "$name")
  use_windows=0
  case $mode in
    always) use_windows=1 ;;
    fs)
      if on_windows_fs; then
        use_windows=1
        # Under WSL interop a Windows exe gets a piped stdin once stdout is
        # piped, so a tool that reads piped stdin would wait on it. Use the
        # Linux tool then, unless data really is piped in.
        if [ "$reads" = 1 ] && [ ! -t 1 ] && ! stdin_has_data; then
          use_windows=0
        fi
      fi
      ;;
  esac
  if [ "$use_windows" = 1 ]; then
    if target=$(find_windows "$exe"); then
      return 0
    fi
    if [ "$mode" = always ]; then
      echo "wslexe: $exe not found on PATH or the Windows PATH" >&2
      return 1
    fi
    use_windows=0
  fi
  if ! target=$(path_lookup "$name"); then
    echo "wslexe: $name not found on PATH" >&2
    return 1
  fi
}

helper() {
  case ${1-} in
    which)
      shift
      local name status=0
      for name in "$@"; do
        decide "$name"
        case $? in
          0) printf '%s\n' "$target" ;;
          2) command -v -- "$name" || status=1 ;;
          *) status=1 ;;
        esac
      done
      return $status
      ;;
    list)
      local name
      for name in "${wslexe_names[@]}"; do
        wslexe_config "$name"
        printf '%-22s %-6s' "$name" "$mode"
        [ "$reads" = 1 ] && printf ' reads-stdin-when-piped'
        [ ${#extra[@]} -gt 0 ] && printf ' windows-args: %s' "${extra[*]}"
        printf '\n'
      done
      ;;
    _warm)
      # Refill the cache for every command (run at switch time)
      local name
      rm -rf "$cache_dir"
      for name in "${wslexe_names[@]}"; do
        resolve_windows "$(exe_name "$name")" >/dev/null ||
          echo "wslexe: $(exe_name "$name") not found on the Windows PATH" >&2
      done
      return 0
      ;;
    *)
      cat >&2 <<'EOF'
usage: wslexe which <command>...   show what runs for each command here
       wslexe list                 list managed commands
EOF
      return 1
      ;;
  esac
}

name=${0##*/}
if [ "$name" = wslexe ]; then
  helper "$@"
  exit
fi

decide "$name" || exit 127
if [ "$use_windows" = 1 ]; then
  # A background job must not read the terminal; Linux stops it with
  # SIGTTIN, but a Windows exe would take the input instead
  if [ -t 0 ] && in_background; then
    exec "$target" "${extra[@]}" "$@" </dev/null
  fi
  exec "$target" "${extra[@]}" "$@"
fi
exec "$target" "$@"
