# Locale and timezone settings for Japan
{
  den.aspects.locale.nixos = {
    time.timeZone = "Asia/Tokyo";

    # English, 24-hour clock and ISO 8601 dates (2026-11-22) for every program;
    # DMS's clock follows it with clockFormat "auto".
    i18n.extraLocaleSettings.LC_TIME = "en_DK.UTF-8";
  };
}
