import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Modules.Plugins

// Show the wallpaper pick-wallpaper chooses, every hour and at sunrise and
// sunset. The day/night period is the one DMS's location-based night mode
// computes (NightModeService), so the wallpaper and the blue light filter
// change together.
PluginComponent {
    id: root

    property string pickCommand: pluginData?.pickCommand || ""
    property string wallpaperRoot: pluginData?.wallpaperRoot || ""

    // Wait for a computed sunrise/sunset schedule. Until then the backend
    // reports isDay = true as a placeholder, with the zero time as sunrise;
    // following it would switch to a day wallpaper and back at night.
    readonly property bool ready: !!NightModeService.gammaSunriseTime && !NightModeService.gammaSunriseTime.startsWith("0001-")
    readonly property string period: NightModeService.gammaIsDay ? "day" : "night"

    function apply() {
        if (!ready || !pickCommand || !wallpaperRoot)
            return;
        Proc.runCommand("dayNightWallpaper", [pickCommand, wallpaperRoot, period], (output, exitCode) => {
            const path = output.trim();
            if (exitCode !== 0 || !path) {
                console.warn("[DayNightWallpaper] pick-wallpaper failed with exit code", exitCode);
                return;
            }
            if (path !== SessionData.wallpaperPath)
                SessionData.setWallpaper(path);
        });
    }

    SystemClock {
        precision: SystemClock.Hours
        onHoursChanged: root.apply()
    }

    onReadyChanged: apply()
    onPeriodChanged: apply()
    onPickCommandChanged: apply()
    onWallpaperRootChanged: apply()
    Component.onCompleted: apply()
}
