import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

// Switch the wallpaper folder at sunrise and sunset. The day/night period is
// the one DMS's location-based night mode computes (NightModeService), so the
// wallpaper and the blue light filter change together.
PluginComponent {
    id: root

    property string dayFolder: pluginData?.dayFolder || ""
    property string nightFolder: pluginData?.nightFolder || ""

    // Wait for a computed sunrise/sunset schedule. Until then the backend
    // reports isDay = true as a placeholder, with the zero time as sunrise;
    // following it would switch to a day wallpaper and back at night.
    readonly property bool ready: !!NightModeService.gammaSunriseTime && !NightModeService.gammaSunriseTime.startsWith("0001-")
    readonly property string folder: NightModeService.gammaIsDay ? dayFolder : nightFolder

    function apply() {
        if (!ready || !folder)
            return;
        // Keep the current wallpaper if it already belongs to this period, so
        // restarting DMS does not reshuffle it.
        if (SessionData.wallpaperPath.startsWith(folder + "/"))
            return;
        console.info("[DayNightWallpaper]", NightModeService.gammaIsDay ? "day" : "night", "->", folder);
        // Not cycleFromFolder(): it passes an empty current path, which always
        // selects the folder's first file. The current wallpaper is outside
        // this folder, so listing with it picks a random one (honoring
        // wallpaperCyclingRandom); interval cycling then stays in this folder.
        WallpaperCyclingService.listWallpapers(folder, SessionData.wallpaperCyclingRecursive, SessionData.wallpaperPath, "", false);
    }

    onReadyChanged: apply()
    onFolderChanged: apply()
    Component.onCompleted: apply()
}
