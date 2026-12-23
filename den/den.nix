# den: aspect-oriented host configurations (https://den.denful.dev).
# Every file under den/ is a flake-parts module, loaded with import-tree.
# Hosts move here one at a time from flake.nix's nixosConfigurations.
{ den, inputs, ... }:
{
  imports = [ inputs.den.flakeModule ];

  # Opt out of the pre-2027 transition: user-scope OS content stays off hosts
  den.migrations.user-host-content.acknowledged = true;

  # A feature aspect carries both halves: its homeManager part reaches every
  # user of a host that includes it
  den.schema.user.includes = [ den.batteries.host-aspects ];
}
