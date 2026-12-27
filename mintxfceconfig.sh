#!/bin/bash

# 1. Görünüm temasını Adwaita-dark yap
xfconf-query -c xsettings -p /Net/ThemeName -s "Adwaita-dark"

# 2. Fare imleç temasını Adwaita yap
xfconf-query -c xsettings -p /Gtk/CursorThemeName -s "Adwaita"

# 3. Klavye düzenini Türkçe Alt-Q yap
xfconf-query -c keyboard-layout -p /Default/XkbDisable -t bool -s false --create
xfconf-query -c keyboard-layout -p /Default/XkbLayout -t string -s "tr" --create
xfconf-query -c keyboard-layout -p /Default/XkbVariant -t string -s "alt" --create
setxkbmap -layout tr -variant alt

# 4. Fare ve Touchpad ters kaydırma (Reverse scroll direction)
xfconf-query -c pointers -l | grep "/Properties/" | cut -d/ -f2 | sort -u | while read -r dev; do
    xfconf-query -c pointers -p "/$dev/ReverseScrolling" -n -t bool -s true
done

# 5. Firefox Autoscrolling (Firefox kapalıyken etkili olur)
FF_PROFILE=$(find ~/.mozilla/firefox -maxdepth 1 -type d \( -name "*.default-release" -o -name "*.default" \) | head -n 1)
if [ -n "$FF_PROFILE" ]; then
    grep -q 'general.autoScroll' "$FF_PROFILE/user.js" 2>/dev/null || \
        echo 'user_pref("general.autoScroll", true);' >> "$FF_PROFILE/user.js"
fi

# 6. Ekran çözünürlüğü 1366x768 60Hz
ACTIVE_OUTPUT=$(xrandr | grep " connected" | head -n 1 | awk '{print $1}')
if [ -n "$ACTIVE_OUTPUT" ]; then
    xrandr --output "$ACTIVE_OUTPUT" --mode 1366x768 --rate 60
fi