#!/bin/sh
set -eu

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
target_uid=${SUDO_UID:-$(id -u)}
target_user=${SUDO_USER:-$(id -un)}

install -D -m 0755 "$dir/appleremote-touchpad" /usr/local/bin/appleremote-touchpad
install -D -m 0755 "$dir/appleremote-osk" /usr/local/bin/appleremote-osk
sed "s/YOUR_UID/$target_uid/" "$dir/appleremote-touchpad@.service" \
    > /etc/systemd/system/appleremote-touchpad@.service
chmod 0644 /etc/systemd/system/appleremote-touchpad@.service
install -D -m 0644 "$dir/appleremote-osk.service" /etc/systemd/user/appleremote-osk.service
install -D -m 0644 "$dir/72-appleremote-touchpad.rules" /etc/udev/rules.d/72-appleremote-touchpad.rules

if command -v restorecon >/dev/null 2>&1; then
    restorecon -F \
        /usr/local/bin/appleremote-touchpad \
        /usr/local/bin/appleremote-osk \
        /etc/systemd/system/appleremote-touchpad@.service \
        /etc/systemd/user/appleremote-osk.service \
        /etc/udev/rules.d/72-appleremote-touchpad.rules
fi

systemctl daemon-reload
systemctl stop 'appleremote-touchpad@*.service' 2>/dev/null || true
udevadm control --reload
udevadm trigger --subsystem-match=hidraw --action=change

if [ -S "/run/user/$target_uid/bus" ]; then
    sudo -u "$target_user" \
        XDG_RUNTIME_DIR="/run/user/$target_uid" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$target_uid/bus" \
        systemctl --user daemon-reload
    sudo -u "$target_user" \
        XDG_RUNTIME_DIR="/run/user/$target_uid" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$target_uid/bus" \
        systemctl --user enable --now appleremote-osk.service
    sudo -u "$target_user" \
        XDG_RUNTIME_DIR="/run/user/$target_uid" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$target_uid/bus" \
        systemctl --user restart appleremote-osk.service
fi
