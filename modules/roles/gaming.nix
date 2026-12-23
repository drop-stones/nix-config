# Gaming: Steam and friends
{ den, ... }:
{
  den.aspects.gaming.includes = with den.aspects; [
    steam
    wine
  ];
}
