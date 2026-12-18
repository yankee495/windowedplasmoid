# Windowedplasmoid


Note:  This release is for CachyOS/Arch.  However, if you know how to apply the patch you can build it on your OS.

Run **KDE Plasma 6** widgets (plasmoids) as standalone, resizable desktop windows—each with its own **Color Scheme**, **Plasma SVG Style**, **System Monitor preset**, **isolated config profile**, **custom tray icon**, **frameless floating mode**, and **per-widget blur**.

Built on top of upstream `plasmawindowed` (`plasma-workspace`), `windowedplasmoid` unlocks independent multi-instance customization that stock Plasma 6 cannot do on its own.

## 🔗 Related Projects

- **[plasma-sensor-mods](https://github.com/yankee495/plasma-sensor-mods)** — Companion patches for KDE Plasma 6 System Monitor adding **3-decimal precision** (`Volts`, `Watts`, `Amps`), **integer fan RPMs**, and **full Intel Arc (`i915` & `Xe`) GPU sensors**.


## 🤔 Why Use `windowedplasmoid` Instead of Standard Desktop Widgets?

- **Assign Widgets to Specific Monitors (Screens):** Using KWin Window Rules, you can lock any widget to a specific display/screen so it always appears on the exact monitor you want—even across multi-monitor setups.

- **Quick Resize & Window Menu (`Alt+F3`):** Press **`Alt+F3`** while a widget is focused to open KWin's window operations menu at any time—even when the titlebar is hidden—to move, resize, toggle the titlebar, or configure window rules on the fly.

- **Pure Floating Widgets With Zero Clutter:** Omit `--statusnotifier` and hide the titlebar/taskbar entry via KWin Window Rules to get a widget (such as a round Analog Clock) with **no titlebar, no task manager button, and no tray icon** that looks and behaves just like a standard desktop widget—while keeping full KWin window management.

- **Independent Styling Per Widget:** Run multiple widgets side by side, each with its own Plasma SVG theme (`-t`), solid color scheme (`-s`), System Monitor preset (`--preset`), and blur setting (`--blur`).

## 🔄 Recommended Workflow (Building & Storing Presets)

Follow this workflow whenever creating or migrating System Monitor widgets for `windowedplasmoid`:

1. **Always Build Your Widget in the System Monitor App First:**

   - Open **System Monitor** (`plasma-systemmonitor`) and build your custom page with all desired sensors and **custom sensor labels**.

   - **Export the `.page` file** right from System Monitor so you always have a backup of your custom widget.

   - Give the page a **unique name** before exporting/creating the widget.

2. **Create a Desktop Widget From Your Page:**

   - Right-click your page in System Monitor and select **Create Desktop Widget** (or add it to your desktop).

3. **Save It as a Preset With a Unique Name:**

   - Right-click the newly created desktop widget → **Configure...** → go to the **Appearance** / preset section and **store the widget as a preset using its unique name**.

   - If the widget does not have a unique name yet, give it one before storing the preset.

4. **Why Storing a Preset Matters:**

   - Storing a preset is **how `windowedplasmoid` inherits your custom sensor labels** and layout configuration.

   - While simple widgets like the Analog Clock (`org.kde.plasma.analogclock`) do not need a preset, multi-purpose plugins like `org.kde.plasma.systemmonitor`—which can display temperatures, CPU speeds, voltages, fan speeds, or network speeds—rely on `--preset "<PresetName>"` to load the exact sensor face you built.

## 💡 Tips & Tricks

- **Store Presets for Existing Desktop Widgets:** If you already have desktop widgets you want to run with `windowedplasmoid`, open their configuration and store each one as a preset with a **unique name** first.

- **System Tray Icon Hiding (`--statusnotifier`):** When using `--statusnotifier`, your widget's tray icon may initially appear inside the **hidden tray popup menu** (click the **up-arrow `▲`** in your System Tray to view it). To keep it visible directly in the tray bar at all times, right-click the System Tray → **Configure System Tray...** → **Entries** → find your widget and set it to **Always shown**.

- **Round Clocks & Floating Widgets (`--no-bg`):** For round widgets like `org.kde.plasma.analogclock`, always include **`--no-bg`**, otherwise Plasma will draw a rectangular background box behind the circular dial.

- **Hiding Titlebars & Making Size/Position Permanent:**

  - Click the window's titlebar menu button (or press **`Alt+F3`**) → **More Actions** → **No Titlebar and Frame** to hide the titlebar immediately.

  - To make it permanent across reboots, open **More Actions → Configure Special Window Settings...** (or **Configure Special Application Settings...**) and add:

    - **No titlebar and frame** → `Force` → `Yes`

    - **Skip taskbar** / **Skip switcher** → `Force` → `Yes` (optional, for a clean desktop-widget feel)

    - **Size**, **Position**, and **Screen** → `Force` (or `Apply Initially`)

  - **Tip:** Whenever you resize or reposition a widget, remember to **update its Size and Position in KWin Window Rules** so those changes remain after a reboot.

- **Custom Tray & Window Icons (`--icon`):**

  - Common system icons like `--icon clock` and `--icon speedometer` work out of the box, or you can use **any icon** from any custom icon theme you have installed—or drop your own custom icon file into your local icon theme folder (`~/.local/share/icons/<your-theme>/`).

## 🚀 Usage Examples & Autostart Script

### Analog Clock Examples (`-t` + `--no-bg`)

Launch a floating round clock using built-in or third-party Plasma styles such as `"Breeze"`, `"BreezeDark"`, or `"ExposeAir"`:

```
windowedplasmoid --icon clock --minimized --statusnotifier --t "Breeze" --no-bg org.kde.plasma.analogclock &
windowedplasmoid --icon clock --minimized --statusnotifier --t "BreezeDark" --no-bg org.kde.plasma.analogclock &
windowedplasmoid --icon clock --minimized --statusnotifier --t "ExposeAir" --no-bg org.kde.plasma.analogclock &
```

### System Monitor Preset Example (`--scheme` + `--preset`)

Launch a dedicated Network Speed monitor using your stored preset:

```
windowedplasmoid --icon speedometer --minimized --statusnotifier --scheme "Breeze" --preset "Network Speed" org.kde.plasma.systemmonitor &
```

### Unified Autostart Script (One Variable Re-Themes Everything)

While you can create separate startup scripts for each widget, putting all of your widgets into **one startup script** with a `SCHEME` variable at the top lets you re-theme every widget at once simply by changing that single variable:

```
#!/bin/bash

# Change this single variable to re-theme all of your widgets using this startup script.
SCHEME="Breeze"

# Give KWin a brief moment on login if needed
sleep 1

windowedplasmoid --icon speedometer --minimized --statusnotifier --scheme "$SCHEME" --preset "Network Speed" org.kde.plasma.systemmonitor &

windowedplasmoid --icon clock --minimized --statusnotifier --t "$SCHEME" --no-bg org.kde.plasma.analogclock &
```

> **Note on `&`:** The trailing **`&`** runs each `windowedplasmoid` command in the background so your script launches all widgets simultaneously instead of pausing and waiting for the first widget window to close before starting the next one.

## ✨ KWin Glass & Per-Widget Blur (`--blur`)

- **Unblurred by Default:** Every `windowedplasmoid` window stays crystal-clear and unblurred by default—working out of the box with both **KDE's built-in Blur** and **KWin Glass** (`kwin-effect-glass` / Better Blur) at default settings.

- **Opt-In Per-Widget Blur (`--blur`):** Pass **`--blur`** on individual widgets whenever you want frosted glass behind a translucent `-t` Plasma style.

- **KWin Glass Tinting & Global Variations:** Because `--blur` hooks into KWin's native blur pipeline, KWin Glass's **strength**, **contrast**, and **tinting** sliders apply automatically to all `--blur` widgets at once—letting you darken translucent widgets over bright white browser windows while still seeing your wallpaper underneath, while leaving non-`--blur` widgets completely clear.

## 🛠️ CLI Reference

```
Usage: windowedplasmoid [options] applet [args...]

Options:
  -d, --qmljsdebugger          Enable QML Javascript debugger
  --statusnotifier             Keep the plasmoid alive in the Notification Area when closed
  -m, --minimized              Start minimized to the system tray (implies --statusnotifier)
  -p, --shell-plugin <plugin>  Force loading the given shell plugin
  -s, --scheme <SchemeName>    Force a specific color scheme (e.g., Breeze, BreezeDark, OxygenDark)
  -t, --plasma-style <Style>   Force a specific Plasma widget style / desktop theme
  --list-plasma-styles         List all available Plasma widget styles and exit
  --list-schemes               List all available color schemes (-s / --scheme) and exit
  --blur                       Enable KWin background blur and contrast behind translucent styles
  --no-bg                      Disable solid background and Plasma SVG frame (floating widgets)
  -P, --profile <ProfileName>  Isolated config profile name so instances never overwrite each other
  --preset <PresetName>        Apply a System Monitor sensor face preset
  -i, --icon <IconName>        Override the window and system tray icon name or file path
  --list-presets               List all available System Monitor presets and exit
  --list-profiles              List all saved profiles in ~/.config/windowedplasmoid and exit
  -v, --version                Displays version information
  -h, --help                   Displays help on commandline options
```

## 📦 Building & Installing (Arch Linux / CachyOS)

Place `windowedplasmoid.patch` and the build script in the same directory and run `./build-windowedplasmoid.sh`. The script automatically:

1. Clones Arch's official `plasma-workspace` packaging blueprint to match your installed Plasma 6 version.

2. Downloads and extracts the matching upstream `plasma-windowed` source.

3. Applies `windowedplasmoid.patch`, generates a standalone `PKGBUILD`, compiles with Ninja across all CPU cores, and installs via `makepkg`.

**Note:** Re-run ./build-windowedplasmoid.sh after major KDE Plasma / Qt updates to rebuild against the matching plasma-workspace version.

## 📄 License

GPL-2.0-or-later (matching upstream plasma-workspace / plasmawindowed).



✨ Example windowed widgets using windowedplasmoid.

![Just a few examples of windowed widgets](Windowedplasmoid_Screenshot.jpg)


