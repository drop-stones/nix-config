# Pick a random wallpaper matching the session's light/dark schedule
# (light 06:00-18:00) and write it to a greeter session file.
#
# Environment variables:
#   LIGHT_DIR   - directory containing light-mode wallpapers
#   DARK_DIR    - directory containing dark-mode wallpapers
#   OUTPUT_FILE - path to write the session JSON file

set -l hour (date +%-H)
if test $hour -ge 6 -a $hour -lt 18
    set dir $LIGHT_DIR
else
    set dir $DARK_DIR
end

set wallpaper (fd -t f -d 1 -e jpg -e jpeg -e png -e webp -e avif -e bmp . $dir | shuf -n1)

if test -z "$wallpaper"
    echo "No wallpapers found in $dir" >&2
    exit 1
end

echo "Greeter wallpaper: $wallpaper"

mkdir -p (dirname $OUTPUT_FILE)
printf '{"wallpaperPath":"%s"}\n' $wallpaper > $OUTPUT_FILE
