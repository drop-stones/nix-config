# Locale and timezone settings for Japan
{ lib, host, ... }:
{
  time.timeZone = "Asia/Tokyo";
}
# English, 24-hour clock and ISO 8601 dates (2026-11-22) for every program;
# DMS's clock follows it with clockFormat "auto". nix-darwin has no i18n.
// lib.optionalAttrs (host.platform != "darwin") {
  i18n.extraLocaleSettings.LC_TIME = "en_DK.UTF-8";
}
