# Wallpapers sorted by time of day: the wallpapers repository (day/, night/)
# plus images picked from the desktop wallpaper packages in nixpkgs.
# Every file is copied (not linked) so that pickers listing regular files
# see them; store optimisation deduplicates the copies. JPEG XL images are
# converted to JPEG, which the greeter's picker and DMS can read.
{
  lib,
  runCommand,
  imagemagick,
  src,
  pantheon,
  budgie-backgrounds,
  kdePackages,
  pop-wallpapers,
  fedora-backgrounds,
  cosmic-wallpapers,
  system76-wallpapers,
}:
let
  # Mostly Unsplash photos; nixpkgs lists the package as public domain
  elementary = "${pantheon.elementary-wallpapers}/share/backgrounds";
  budgie = "${budgie-backgrounds}/share/backgrounds/budgie"; # CC0
  kde = "${kdePackages.plasma-workspace-wallpapers}/share/wallpapers"; # CC BY-SA 4.0 / LGPL 3.0
  pop = "${pop-wallpapers}/share/backgrounds/pop"; # CC BY-SA 4.0 / public domain
  fedora = "${fedora-backgrounds.f32}/share/backgrounds/f32/extras"; # CC BY-SA 4.0
  cosmic = "${cosmic-wallpapers}/share/backgrounds/cosmic"; # NASA / ESA images
  system76 = "${system76-wallpapers}/share/backgrounds/system76"; # CC BY-SA 4.0

  # <time> = { <file name without extension> = <source image>; }
  packaged = {
    day = {
      elementary-body-of-water = "${elementary}/A Large Body of Water Surrounded By Mountains.jpg";
      elementary-ashim-dsilva = "${elementary}/Ashim DSilva.jpg";
      elementary-footprints-in-the-sand = "${elementary}/A Trail of Footprints In The Sand.jpg";
      elementary-canazei-granite-ridges = "${elementary}/Canazei Granite Ridges.jpg";
      elementary-morskie-oko = "${elementary}/Morskie Oko.jpg";
      elementary-mr-lee = "${elementary}/Mr. Lee.jpg";
      elementary-nattu-adnan = "${elementary}/Nattu Adnan.jpg";
      elementary-odin = "${elementary}/odin.jpg";
      elementary-spacex = "${elementary}/Photo by SpaceX.jpg";
      elementary-valley = "${elementary}/Photo of Valley.jpg";
      elementary-snow-capped-mountain = "${elementary}/Snow-Capped Mountain.jpg";
      elementary-sunset-by-the-pier = "${elementary}/Sunset by the Pier.jpg";
      budgie-beacon-street-sunset = "${budgie}/beacon-street-sunset.jxl";
      budgie-canyon-wren = "${budgie}/canyon-wren.jxl";
      budgie-casa-mila = "${budgie}/casa-mila.jxl";
      budgie-lake-sherburne = "${budgie}/lake-sherburne.jxl";
      budgie-piazza-gae-aulenti = "${budgie}/piazza-gae-aulenti.jxl";
      budgie-roman-colosseum = "${budgie}/roman-colosseum.jxl";
      budgie-tea-gardens = "${budgie}/tea-gardens.jxl";
      kde-by-the-water = "${kde}/BytheWater/contents/images/2560x1600.jpg";
      kde-cold-ripple = "${kde}/ColdRipple/contents/images/2560x1600.jpg";
      kde-evening-glow = "${kde}/EveningGlow/contents/images/2560x1600.jpg";
      kde-fallen-leaf = "${kde}/FallenLeaf/contents/images/2560x1600.jpg";
      kde-kite = "${kde}/Kite/contents/images/2560x1600.jpg";
      kde-mountain = "${kde}/Mountain/contents/images/5120x2880.png";
      kde-path = "${kde}/Path/contents/images/2560x1600.jpg";
      kde-summer-1am = "${kde}/summer_1am/contents/images/2560x1600.jpg";
      pop-dolomites = "${pop}/benjamin-voros-250200.jpg";
      pop-grand-canyon = "${pop}/jad-limcaco-183877.jpg";
      pop-sand-dunes = "${pop}/jared-evans-119758.jpg";
      pop-monument-valley = "${pop}/jasper-van-der-meij-97274-edit.jpg";
      pop-mountain-lake = "${pop}/sean-afnan-244576.jpg";
      fedora-amboseli-sunset = "${fedora}/ambosli-sunset.jpg";
      fedora-gardens-by-the-bay = "${fedora}/gardens-on-the-bay-in-singapore.jpg";
      fedora-groyne-lighthouse = "${fedora}/groyne-lighthouse-before-dawn.jpg";
      fedora-nature = "${fedora}/nature.jpg";
      fedora-ocean-approach = "${fedora}/ocean-approach.jpg";
      fedora-reflections = "${fedora}/reflections.jpg";
      fedora-sloped-earth = "${fedora}/sloped-earth.jpg";
      fedora-snowfield-golden-hour = "${fedora}/snowfield-and-golden-hour.jpg";
      fedora-white-mountains = "${fedora}/the-white-mountains-nh.png";
      system76-old-man-smoked-his-pipe = "${system76}/System76-Old_Man_Smoked_His_Pipe-by_Ian_Hex_of_LightSweep.jpg";
    };
    night = {
      budgie-singaporean-cityscape = "${budgie}/singaporean-cityscape.jxl";
      elementary-odin-dark = "${elementary}/odin-dark.jpg";
      kde-darkest-hour = "${kde}/DarkestHour/contents/images/2560x1600.jpg";
      kde-mountain-dark = "${kde}/Mountain/contents/images_dark/5120x2880.png";
      pop-star-trails = "${pop}/ahmadreza-sajadi-10140-edit.jpg";
      pop-earth-at-night = "${pop}/nasa-53884.jpg";
      cosmic-stormy-stellar-nursery = "${cosmic}/A_stormy_stellar_nursery_esa_379309.jpg";
      cosmic-orion-nebula = "${cosmic}/orion_nebula_nasa_heic0601a.jpg";
      cosmic-tarantula-nebula = "${cosmic}/tarantula_nebula_nasa_PIA23646.jpg";
      fedora-night-sky = "${fedora}/night-sky.jpg";
      fedora-scituate-lighthouse = "${fedora}/scituate-lighthouse.png";
    };
  };

  install =
    time: name: path:
    let
      ext = lib.toLower (lib.last (lib.splitString "." path));
    in
    if ext == "jxl" then
      ''magick "${path}" -quality 95 "$out/${time}/${name}.jpg"''
    else
      ''cp "${path}" "$out/${time}/${name}.${ext}"'';
in
runCommand "wallpapers" { nativeBuildInputs = [ imagemagick ]; } ''
  for time in day night; do
    mkdir -p "$out/$time"
    cp ${src}/"$time"/* "$out/$time/"
  done
  ${lib.concatLines (
    lib.concatLists (
      lib.mapAttrsToList (time: images: lib.mapAttrsToList (install time) images) packaged
    )
  )}
''
