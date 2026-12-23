# Workstation: a machine with a graphical desktop that a person sits at
{ den, ... }:
{
  den.aspects.workstation.includes = [ den.aspects."1password" ];
}
