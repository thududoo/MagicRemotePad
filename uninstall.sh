#!/bin/sh
set -eu

target_uid=${SUDO_UID:-$(id -u)}
target_user=${SUDO_USER:-$(id -un)}

if [ -S "/run/user/$target_uid/bus" ]; then
    sudo -u "$target_user" \
        XDG_RUNTIME_DIR="/run/user/$target_uid" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$target_uid/bus" \
        systemctl --user disable --now appleremote-osk.service 2>/dev/null || true
fi

systemctl stop 'appleremote-touchpad@*.service' 2>/dev/null || true
rm -f \
    /etc/udev/rules.d/72-appleremote-touchpad.rules \
    /etc/systemd/system/appleremote-touchpad@.service \
    /etc/systemd/user/appleremote-osk.service \
    /usr/local/bin/appleremote-touchpad \
    /usr/local/bin/appleremote-osk

udevadm control --reload
systemctl daemon-reload
if [ -S "/run/user/$target_uid/bus" ]; then
    sudo -u "$target_user" \
        XDG_RUNTIME_DIR="/run/user/$target_uid" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$target_uid/bus" \
        systemctl --user daemon-reload 2>/dev/null || true
fi
