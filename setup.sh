#!/usr/bin/env bash
# Mission Center setup for Linux: network usage per app, CPU and GPU temperature charts, start at login.
# Usage: ./setup.sh [--vitals]    --vitals also adds live numbers to the GNOME top bar
set -euo pipefail

app=io.missioncenter.MissionCenter
vitals=Vitals@CoreCoding.com
helper="$HOME/.local/bin/nethogs"
with_vitals=no

case "${1:-}" in
    "") ;;
    --vitals) with_vitals=yes ;;
    *) echo "Usage: $0 [--vitals]" >&2; exit 1 ;;
esac

step() { printf '\n==> %s\n' "$*"; }
die() { echo "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

[[ $EUID -ne 0 ]] || die "Run this as your normal user. It asks for your password when it needs it."
have flatpak || die "Flatpak is required."

step "Mission Center"
flatpak info "$app" >/dev/null 2>&1 || flatpak install -y flathub "$app"

step "Network speed per app"
# Mission Center reads this from nethogs. The copy in ~/.local/bin keeps its permission when a
# package manager updates the original.
if [[ ! -x "$helper" ]]; then
    src=""
    for candidate in "$(command -v nethogs || true)" /usr/sbin/nethogs /home/linuxbrew/.linuxbrew/sbin/nethogs; do
        [[ -n "$candidate" && -x "$candidate" ]] && { src="$candidate"; break; }
    done
    if [[ -z "$src" ]]; then
        have brew || die "Install nethogs with your package manager, then run this again."
        brew install nethogs
        src="$(brew --prefix)/sbin/nethogs"
    fi
    mkdir -p "$HOME/.local/bin"
    install -m 750 "$(readlink -f "$src")" "$helper"
fi
if [[ "$(getcap "$helper")" != *cap_net_raw* ]]; then
    echo "Your password is needed to let nethogs see network traffic."
    pkexec "$(command -v setcap || echo /usr/sbin/setcap)" \
        cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+ep "$helper"
fi
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) echo "Warning: ~/.local/bin is not in your PATH, so Mission Center will not find nethogs." ;;
esac

step "Charts and window"
flatpak kill "$app" 2>/dev/null || true
while read -r key value; do
    flatpak run --command=gsettings "$app" set "$app" "$key" "$value" </dev/null
done <<'SETTINGS'
performance-page-cpu-graph-bottom 3
performance-page-gpu-graph-middle 2
performance-page-gpu-graph-bottom 5
performance-page-network-use-bytes true
performance-smooth-graphs true
apps-page-remember-sorting true
window-width 1250
window-height 850
SETTINGS

step "Start at login and pin to the dock"
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/$app.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Mission Center
Icon=$app
Exec=flatpak run $app
DESKTOP
if have gsettings && pins="$(gsettings get org.gnome.shell favorite-apps 2>/dev/null)" && [[ "$pins" != *"$app"* ]]; then
    if [[ "$pins" == *"'"* ]]; then pins="${pins%]}, '$app.desktop']"; else pins="['$app.desktop']"; fi
    gsettings set org.gnome.shell favorite-apps "$pins"
fi

if [[ $with_vitals == yes ]]; then
    step "Top bar numbers"
    have gnome-extensions || die "Vitals needs GNOME."
    dir="$HOME/.local/share/gnome-shell/extensions/$vitals"
    [[ -d "$dir" ]] || gdbus call --session --timeout 120 --dest org.gnome.Shell.Extensions \
        --object-path /org/gnome/Shell/Extensions \
        --method org.gnome.Shell.Extensions.InstallRemoteExtension "$vitals" >/dev/null || true
    for _ in {1..15}; do [[ -d "$dir/schemas" ]] && break; sleep 1; done
    [[ -d "$dir/schemas" ]] || die "Vitals was not installed. Get it from https://extensions.gnome.org/extension/1460/vitals/ and run this again."

    sensors="'_processor_usage_'"
    names="$(cat /sys/class/hwmon/hwmon*/name 2>/dev/null || true)"
    if grep -qx k10temp <<<"$names"; then sensors+=", '_temperature_k10temp_tctl_'"
    elif grep -qx coretemp <<<"$names"; then sensors+=", '_temperature_coretemp_cpu_0_'"; fi
    sensors+=", '_memory_usage_'"
    if grep -qx spd5118 <<<"$names"; then sensors+=", '_temperature_spd5118_temp1_'"; fi
    if have nvidia-smi; then sensors+=", '_gpu#1_utilization_', '_temperature_gpu_'"; fi
    sensors+=", '__network-rx_max__', '__network-tx_max__'"

    vset() { gsettings --schemadir "$dir/schemas" set org.gnome.shell.extensions.vitals "$@"; }
    vset hot-sensors "[$sensors]"
    vset show-gpu true
    vset update-time 3
    vset include-public-ip false   # otherwise it asks an outside service for your IP address
    vset monitor-cmd "flatpak run $app"
    # Vitals only reads the sensor list when it starts.
    gnome-extensions disable "$vitals"; sleep 1; gnome-extensions enable "$vitals"
fi

step "Done"
setsid -f flatpak run "$app" >/dev/null 2>&1 </dev/null
echo "Mission Center is opening. Right-click a chart to change what it shows."
