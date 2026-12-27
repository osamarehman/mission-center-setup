#!/usr/bin/env bash
# Removes what setup.sh added. Keeps Mission Center and Vitals installed.
set -euo pipefail

app=io.missioncenter.MissionCenter
rm -f "$HOME/.local/bin/nethogs" "$HOME/.config/autostart/$app.desktop"
flatpak kill "$app" 2>/dev/null || true
for key in performance-page-cpu-graph-bottom performance-page-gpu-graph-middle performance-page-gpu-graph-bottom \
    performance-page-network-use-bytes performance-smooth-graphs apps-page-remember-sorting window-width window-height; do
    flatpak run --command=gsettings "$app" reset "$app" "$key"
done
echo "Removed the network helper, the login entry and the chart settings."
echo "To remove the apps too: flatpak uninstall $app; gnome-extensions uninstall Vitals@CoreCoding.com"
