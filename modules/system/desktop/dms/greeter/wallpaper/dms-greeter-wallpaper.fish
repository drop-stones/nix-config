# Pick a random day or night wallpaper and write it to a greeter session file.
# The session switches at sunrise/sunset; the greeter runs before DMS, so it
# approximates that with a fixed 06:00-18:00 day.
#
# Environment variables:
#   DAY_DIR     - directory containing daytime wallpapers
#   NIGHT_DIR   - directory containing nighttime wallpapers
#   OUTPUT_FILE - path to write the session JSON file

set -l hour (date +%-H)
if test $hour -ge 6 -a $hour -lt 18
    set dir $DAY_DIR
else
    set dir $NIGHT_DIR
end

set wallpaper (fd -t f -d 1 -e jpg -e jpeg -e png -e webp -e avif -e bmp . $dir | shuf -n1)

if test -z "$wallpaper"
    echo "No wallpapers found in $dir" >&2
    exit 1
end

echo "Greeter wallpaper: $wallpaper"

mkdir -p (dirname $OUTPUT_FILE)
printf '{"wallpaperPath":"%s"}\n' $wallpaper > $OUTPUT_FILE
