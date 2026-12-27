## My Dotfiles

![img1](./pics/pic1_clean.png)


![img2](./pics/pic2_stacked.png)


![img3](./pics/pic3_tiled.png)


### Themes

Font Face: Jetbrains Mono

GTK:

 - gtk-icon-theme-name = Vivid-Glassy-Dark-Icons
 - gtk-theme-name = Vivid-Dark-GTK
 - gtk-cursor-theme-name = Twilight-cursors

QT5:
 - colorscheme = oomox-arc-dark.conf

Spicetify Theme: Rose Pine

#### Configs

> **`laptop` branch:** single built-in display (`eDP-1`), no per-display toggles, slimmer Waybar, battery/backlight/power-profile modules, and hypridle dims after 5 min and suspends after 20 min on battery.
>
> **Qylock:** clone/unzip to `/opt/qylock`; the lock shell lives in `~/.local/share/quickshell-lockscreen` with `themes_link` pointing at `/opt/qylock/themes`. Run `config/qylock/setup-time-themes.sh` for the SDDM themes.

 - mako, swaylock, swayidle, and wofi configs
 - ideavmrc for Jetbrains IDE vim configurations
 - kitty terminal 
 - eww desktop widget: copy `server.secret.example` to `~/.config/eww/server.secret` and fill it in, then run `eww reload`
 - Waybar (reqiures waybar_media_display from cargo)
 - R settings - Rprofile and Renviron
 - zshrc
 - xkb: `laptop:shift_paging` option makes Page Up/Down need Shift on the built-in keyboard (copy to `~/.config/xkb`)

#### Scripts
 - clean_dos_formatting.sh - Remove special characters added by Windows
 - java_cert_renewal.sh - Automatically pull SSL certificates into Java keystore
 - sort_directory.sh - Move files from Download folder to a location based on filetype
 - toggle_compositor.sh - Turn compositor on/off for gaming
 - mediaplayer.py - Detects currently playing media
 - switch-windows.py - Window switcher for wofi
 - weather.sh - Get the weather from a location
