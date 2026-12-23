# importModules :: dir -> { host } -> module
#
# Build the module body for a directory that just auto-imports its children,
# always forwarding `host` so that platform-named subdirectories (nixos,
# wsl) are filtered consistently. Replaces the boilerplate:
#   { localLib, ... }: { imports = localLib.listImports { dir = ./.; }; }
# with:
#   { localLib, host, ... }: localLib.importModules ./. { inherit host; }
args:
let
  listImports = import ./internal/listImports.nix args;
in
dir:
{
  host,
}:
{
  imports = listImports { inherit dir host; };
}
