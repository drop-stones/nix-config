{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.wslexe;
  inherit (lib) mkOption types;

  names = lib.unique (cfg.onWindowsFs ++ cfg.always);

  commandOptions = types.submodule {
    options = {
      extraWindowsArgs = mkOption {
        type = types.listOf types.str;
        default = [ ];
        example = [ "--path-separator=/" ];
        description = "Arguments added when the Windows executable runs (not the Linux one).";
      };
      readsStdinWhenPiped = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether the tool reads stdin whenever it is a pipe (e.g. ripgrep
          without a path). Under WSL interop a Windows executable gets a
          piped stdin as soon as its stdout is piped, so such a tool would
          wait on stdin. If set, the Linux tool runs instead when stdout is
          not a terminal and no data is piped in.
        '';
      };
    };
  };

  # Per-command settings as a bash function, prepended to wslexe.bash
  configScript =
    let
      entry =
        name:
        let
          o = cfg.options.${name} or { };
          mode = if lib.elem name cfg.always then "always" else "fs";
          extra = lib.escapeShellArgs (o.extraWindowsArgs or [ ]);
          reads = if o.readsStdinWhenPiped or false then "1" else "0";
        in
        "    ${lib.escapeShellArg name}) mode=${mode}; reads=${reads}; extra=(${extra}) ;;";
    in
    ''
      wslexe_names=(${lib.escapeShellArgs names})
      wslexe_config() {
        case $1 in
      ${lib.concatMapStringsSep "\n" entry names}
          *) return 1 ;;
        esac
      }
    '';

  script = pkgs.writeShellScript "wslexe" (configScript + builtins.readFile ./wslexe.bash);

  package = pkgs.runCommand "wslexe" { } ''
    mkdir -p $out/bin
    ln -s ${script} $out/bin/wslexe
    ${lib.concatMapStringsSep "\n" (name: "ln -s ${script} $out/bin/${lib.escapeShellArg name}") names}
  '';
in
{
  options.programs.wslexe = {
    onWindowsFs = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "git"
        "rg"
      ];
      description = ''
        Commands that run the Windows executable (`<name>.exe`) when the
        working directory is on a Windows drive (/mnt/[a-z]/), and the Linux
        command of the same name elsewhere.
      '';
    };

    always = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "op"
        "cmd.exe"
      ];
      description = ''
        Commands that always run the Windows executable. A name ending in
        `.exe` is used as is; otherwise `.exe` is appended.
      '';
    };

    options = mkOption {
      type = types.attrsOf commandOptions;
      default = { };
      example = lib.literalExpression ''
        {
          fd.extraWindowsArgs = [ "--path-separator=/" ];
          rg.readsStdinWhenPiped = true;
        }
      '';
      description = "Per-command options for commands listed in `onWindowsFs` or `always`.";
    };
  };

  config = lib.mkIf (names != [ ]) {
    assertions = [
      {
        assertion = lib.intersectLists cfg.onWindowsFs cfg.always == [ ];
        message = "programs.wslexe: listed in both onWindowsFs and always: ${toString (lib.intersectLists cfg.onWindowsFs cfg.always)}";
      }
      {
        assertion = lib.all (n: lib.elem n names) (lib.attrNames cfg.options);
        message = "programs.wslexe.options: not listed in onWindowsFs or always: ${
          toString (lib.filter (n: !lib.elem n names) (lib.attrNames cfg.options))
        }";
      }
    ];

    # Ahead of the Linux commands, which the wrappers find by skipping this
    # directory
    home.sessionPath = [ "${package}/bin" ];

    # Resolve every Windows exe once per switch. A miss (e.g. no interop yet)
    # is retried by the command itself on first use.
    home.activation.wslexe = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${package}/bin/wslexe _warm || true
    '';
  };
}
