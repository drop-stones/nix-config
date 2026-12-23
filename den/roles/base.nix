# Base: what every host gets
{ den, ... }:
{
  den.aspects.base.includes = [ den.aspects.fish ];
}
