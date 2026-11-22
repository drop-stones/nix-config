# Apps refer to these generic families, so this is the single place to
# change fonts. Noto everywhere; the CJK fonts cover Japanese.
_: {
  fonts.fontconfig.defaultFonts = {
    sansSerif = [
      "Noto Sans"
      "Noto Sans CJK JP"
    ];
    serif = [
      "Noto Serif"
      "Noto Serif CJK JP"
    ];
    monospace = [
      "0xProto Nerd Font"
      "Noto Sans Mono CJK JP"
    ];
    emoji = [ "Noto Color Emoji" ];
  };
}
