# Workstation: a machine with a graphical desktop that a person sits at
{ den, ... }:
{
  den.aspects.workstation.includes = with den.aspects; [
    niri
    den.aspects."1password"
  ];
}
