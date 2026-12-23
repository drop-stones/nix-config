# den: aspect-oriented host configurations (https://den.denful.dev).
# Every file under modules/ is a flake-parts module, loaded with import-tree;
# paths containing `/_` are skipped (modules that aspects import themselves).
{ den, inputs, ... }:
{
  imports = [ inputs.den.flakeModule ];

  den = {
    # Opt out of the pre-2027 transition: user-scope OS content stays off hosts
    migrations.user-host-content.acknowledged = true;

    # networking.hostName follows the host's name, which `nh os switch` matches
    schema.host.includes = [ den.batteries.hostname ];

    # A feature aspect carries both halves: its homeManager part reaches every
    # user of a host that includes it
    schema.user.includes = [ den.batteries.host-aspects ];
  };
}
