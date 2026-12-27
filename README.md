# Mission Center setup

One script that turns [Mission Center](https://missioncenter.io) into a full task manager for a GNOME
desktop: network speed per app, temperature charts, and live numbers in the top bar.

![Apps page with network speed per app](screenshots/apps.png)

This is a setup for the official Flatpak, not a modified version of the app.

## What you get

- **Network speed per app**, next to CPU, memory, drive and GPU use. Click the column to sort by it.
- **Temperature charts** for the CPU and GPU.
- **Opens at login** and is pinned to the dock.
- **Top bar numbers** (optional, using [Vitals](https://github.com/corecoding/Vitals)): CPU, CPU temperature,
  memory, memory temperature, GPU, GPU temperature, download and upload.

![Top bar numbers](screenshots/top-bar.png)

| GPU | CPU |
|---|---|
| ![GPU page](screenshots/gpu.png) | ![CPU page](screenshots/cpu.png) |

![Memory page](screenshots/memory.png)

## Install

You need GNOME and Flatpak with Flathub, plus either Homebrew or `nethogs` from your package manager.

```bash
git clone https://github.com/osamarehman/mission-center-setup.git
cd mission-center-setup
./setup.sh            # Mission Center only
./setup.sh --vitals   # with the top bar numbers
```

It asks for your password once, then restarts Mission Center. With `--vitals`, GNOME also asks you to
confirm installing the extension.

## Change what a chart shows

Right-click a chart:

- **CPU:** Change Bottom Graph To > Temperature, Power Draw or Clock Speed
- **GPU:** Change Middle Graph To or Change Bottom Graph To > Temperature, Memory Usage, Power Draw,
  Clock Speeds or Encode/Decode

![Chart menu](screenshots/chart-menu.png)

Mission Center has no memory temperature chart. The top bar shows it if your memory has a DDR5 sensor.

## Why it needs your password

Mission Center gets network speed per app from `nethogs`, which has to see network traffic and which
process it belongs to. The script puts a copy in `~/.local/bin` and gives that one file these
capabilities, so nothing runs as root:

`cap_net_admin`, `cap_net_raw`, `cap_dac_read_search`, `cap_sys_ptrace`

Any program running as you can then use that copy to see your network traffic. `./uninstall.sh` removes it.

## Tested on

Bazzite (Fedora 45), GNOME 51, Mission Center 1.2.0, nethogs 0.9.0, Vitals 86, AMD Ryzen CPU and NVIDIA GPU.
Intel CPU temperature in the top bar is untested. Top bar GPU numbers are only set up for NVIDIA.

## Credits

[Mission Center](https://gitlab.com/mission-center-devs/mission-center),
[Vitals](https://github.com/corecoding/Vitals) and [nethogs](https://github.com/raboof/nethogs) do the work.
