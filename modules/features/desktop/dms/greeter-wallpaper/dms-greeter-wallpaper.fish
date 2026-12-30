# Write the current wallpaper to a greeter session file.
# The session switches at sunrise/sunset; the greeter runs before DMS, so it
# approximates that with a fixed 06:00-18:00 day.
#
# Environment variables:
#   WALLPAPER_DIR - the wallpapers package
#   OUTPUT_FILE   - path to write the session JSON file

set -l hour (date +%-H)
set -l period night
if test $hour -ge 6 -a $hour -lt 18
    set period day
end

set -l wallpaper (pick-wallpaper $WALLPAPER_DIR $period)
or exit 1

echo "Greeter wallpaper: $wallpaper"

mkdir -p (dirname $OUTPUT_FILE)
printf '{"wallpaperPath":"%s"}\n' $wallpaper > $OUTPUT_FILE
