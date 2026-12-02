# Imperial Fitness: Brand Assets

## Colours

| Name | Hex | Use |
| --- | --- | --- |
| Imperial Gold | `#D4A017` | Crown, motto |
| Royal Purple | `#4B2A7B` | Name, pulse line, icon background |

Font: **Montserrat** (ExtraBold for the name, SemiBold for the motto). In the SVG files the text is already converted to outlines, so they look the same without the font installed.

Motto: **Measure. Move. Master.** Second line for marketing: **Fitness for Every Body.**

## Where the tagline goes

**Use the tagline in these places:**

- The full logo (already included in `imperial-fitness-logo` and `imperial-fitness-logo-horizontal`)
- The welcome screen on first launch, under the logo
- The Google Play listing: short description and feature graphic
- Marketing: social media, flyers, posters, the website

**Do not put the tagline in these places:**

- The home screen or any everyday screen: these are for the user's data and next action
- App bars, menus or settings
- The launcher icon: crown only, as text is unreadable at icon size

**Language:** keep "Measure. Move. Master." in English everywhere, including when the app is set to Pidgin, so the brand stays recognisable. "Your Body Na Your Kingdom" is a separate Pidgin line for social media campaigns only. It is not a translation of the tagline and does not appear in the app.

## Files

### `brand/logo/`

Each version comes as SVG (use this wherever possible, sharp at any size) and as a 2048 px PNG.

| File | Use |
| --- | --- |
| `imperial-fitness-logo` | Main logo: crown above name and motto |
| `imperial-fitness-logo-horizontal` | Crown beside the text, for headers and banners |
| `imperial-fitness-app-icon` | Gold crown on a purple rounded square |
| `imperial-fitness-symbol` | Crown only, transparent background |
| `imperial-fitness-symbol-black` / `-white` | One-colour versions for print, shirts, stamps |

### `android/`

| Path | Use |
| --- | --- |
| `play-store/ic_launcher-playstore-512.png` | Google Play listing icon (512 x 512, full square; Play adds the rounded mask) |
| `svg/` | Source SVGs for the launcher icon PNGs |

The launcher icons themselves are installed in the app at `app/android/app/src/main/res/`:

- `mipmap-anydpi-v26/ic_launcher.xml` and `ic_launcher_round.xml`: adaptive icon (Android 8 and later), purple background + gold crown foreground
- `drawable/ic_launcher_foreground.xml`: crown as a vector, sized inside the 66 dp safe zone so no launcher mask cuts it off
- `drawable/ic_launcher_monochrome.xml`: single-colour layer for themed icons on Android 13 and later
- `values/ic_launcher_background.xml`: the purple background colour
- `mipmap-*/ic_launcher.png` and `ic_launcher_round.png`: fallback PNGs for older phones (48 to 192 px)

## Regenerating

The scripts in `tools/brand/` rebuild everything from the crown geometry:

```
python3 tools/brand/build_logo.py <output-folder>      # logo SVGs (needs fontTools and Montserrat[wght].ttf)
python3 tools/brand/android_icons.py <output-folder>   # Android icons (needs shapely and rsvg-convert)
```

Edit the crown shape in one place (the point coordinates near the top of each script) and re-run both.
