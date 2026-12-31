# Mission Center setup: a Windows-style Task Manager for Linux and GNOME

One script that turns [Mission Center](https://missioncenter.io) into a full Linux system monitor:
**network usage per app**, **CPU and GPU temperature charts**, and live CPU, RAM, GPU and network speed in
the GNOME top bar.

**Website:** https://osamarehman.github.io/mission-center-setup/

![Mission Center on Linux showing network usage per app, with CPU, memory, drive and GPU use](docs/screenshots/mission-center-network-usage-per-app.png)

This sets up the official Mission Center Flatpak. It is not a modified version of the app.

## Features

- **Network speed per app and process**, next to CPU, memory, drive and GPU use. Click the column to sort by it.
- **CPU temperature and GPU temperature charts**, which you can switch to power draw or clock speed.
- **Opens at login** and is pinned to the dock.
- **System monitor in the GNOME top bar** (optional, using the [Vitals](https://github.com/corecoding/Vitals)
  extension): CPU, CPU temperature, RAM, RAM temperature, GPU, GPU temperature, download and upload speed.

![GNOME top bar system monitor with CPU, RAM and GPU temperature and network speed](docs/screenshots/gnome-top-bar-system-monitor-vitals.png)

| GPU usage and temperature | CPU usage and temperature |
|---|---|
| ![Mission Center NVIDIA GPU usage, memory and temperature charts](docs/screenshots/mission-center-nvidia-gpu-temperature-chart.png) | ![Mission Center CPU usage and temperature charts](docs/screenshots/mission-center-cpu-temperature-chart.png) |

![Mission Center memory and swap usage charts](docs/screenshots/mission-center-memory-usage.png)

## Install

You need GNOME and Flatpak with Flathub, plus either Homebrew or `nethogs` from your package manager.

```bash
git clone https://github.com/osamarehman/mission-center-setup.git
cd mission-center-setup
./setup.sh            # Mission Center only
./setup.sh --vitals   # with the GNOME top bar monitor
```

It asks for your password once, then restarts Mission Center. With `--vitals`, GNOME also asks you to
confirm installing the extension.

To undo it, run `./uninstall.sh`. That keeps Mission Center and Vitals installed.

## Questions

### Why does Mission Center not show network usage per app?

It reads that from `nethogs`, which is not included in the Flatpak. Mission Center needs to find `nethogs` in
your `PATH`, and `nethogs` needs permission to see network traffic. The script does both. To do it by hand,
install `nethogs`, run this, then restart Mission Center:

```bash
sudo setcap cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+ep "$(command -v nethogs)"
```

### How do I show CPU or GPU temperature in Mission Center?

Right-click a chart on the Performance page:

- **CPU:** Change Bottom Graph To > Temperature, Power Draw or Clock Speed
- **GPU:** Change Middle Graph To or Change Bottom Graph To > Temperature, Memory Usage, Power Draw,
  Clock Speeds or Encode/Decode

![Mission Center right-click menu for changing a GPU chart to temperature](docs/screenshots/mission-center-change-chart-menu.png)

### Can it show RAM temperature?

Mission Center has no memory temperature chart. The top bar shows it if your memory has a DDR5 sensor.

### Why does it need my password?

To let `nethogs` see network traffic and which process it belongs to. The script puts a copy in `~/.local/bin`
and gives that one file `cap_net_admin`, `cap_net_raw`, `cap_dac_read_search` and `cap_sys_ptrace`, so nothing
runs as root. Any program running as you can then use that copy to see your network traffic. `./uninstall.sh`
removes it.

### Does it work on Fedora, Ubuntu, Arch or other Linux distributions?

It is tested on Bazzite (Fedora 45) with GNOME 51, Mission Center 1.2.0, nethogs 0.9.0, Vitals 86, an AMD Ryzen
CPU and an NVIDIA GPU. It uses nothing specific to Bazzite, so other distributions with GNOME and Flatpak should
work, but they are untested. So is Intel CPU temperature in the top bar. Top bar GPU numbers are only set up
for NVIDIA.

## Credits

[Mission Center](https://gitlab.com/mission-center-devs/mission-center),
[Vitals](https://github.com/corecoding/Vitals) and [nethogs](https://github.com/raboof/nethogs) do the work.
This project is not affiliated with them.

## Who built this

I'm Usama Rehman, an independent systems and AI engineer. I build custom CRMs, AI phone agents and coded automations, deploy each one on its own server and stay on to run it. If you need a system built for your business, [start a project](https://www.usamarehman.dev/#contact).

## License

[MIT](LICENSE). This covers the scripts and documentation here. Mission Center, Vitals and nethogs have their own licenses.
