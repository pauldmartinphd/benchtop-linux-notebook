# Power management

[Notebook](../../README.md) · [System services](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I verified that tuned and tuned-ppd ran on [Build16.1](../../Test%20Results/Agama%20VM/Build16.1.md). On the [first installation](../../Test%20Results/Agama%20VM/Build15.8.md) SELinux prevented tuned-ppd from opening its log. The correction to the label of `/var/log/tuned` allowed the service to start. I have yet to compare the effect of the profiles below on battery life or application latency.

I keep the [behavior at the disk prompt](Boot%20and%20Init.md#the-disk-prompt-and-restarts) separate because the services that normally manage power have not started at that point.

## tuned

tuned is a system tuning daemon that applies pre-defined or custom tuning profiles. It adjusts sysctl settings, I/O scheduler, CPU governor, kernel parameters, and more based on the active profile.

### Generate a custom profile from powertop recommendations

    sudo powertop2tuned --enable custom-desktop

This creates a tuned profile at `/etc/tuned/custom-desktop/tuned.conf` based on powertop's power-saving recommendations. Review and edit the generated profile before deploying — power-saving changes can affect device behavior, especially USB autosuspend.

### Enable tuned

    sudo systemctl enable --now tuned
    tuned-adm active                  # Show current profile
    tuned-adm list                    # Show available profiles
    tuned-adm profile desktop         # Set desktop profile (balanced)
    tuned-adm profile throughput-performance  # For build servers / benchmarks

### Profiles to evaluate

* `desktop` — Balanced power/performance for desktop use (inherits from `balanced`, adds input device latency tweaks)
* `latency-performance` — Minimum latency, maximum CPU performance (good for audio production)
* `throughput-performance` — Maximum throughput (good for compilations, servers)
* `powersave` — Maximum battery life
* Custom: Create a desktop-gaming profile that inherits from `desktop` but adds gaming-specific tweaks (THP, scheduler, etc.)

### Custom Profile Example

#### /etc/tuned/desktop-gaming/tuned.conf

    [main]
    include=desktop

    [vm]
    transparent_hugepages=always
    transparent_hugepage.defrag=defer+madvise

    [sysctl]
    kernel.split_lock_mitigate=0
    vm.compaction_proactiveness=0

## Closing the lid while docked

On [silversurfer](../../Personal/Thunderbolt%20dock.md#logout-with-the-lid-closed) I found that logind initiated suspend one second after I logged out. I examined `manager_count_external_displays()` in `logind-core.c`. The version I read counts an external connector only while the connector is enabled. Between the end of the user’s display session and the start of the greeter, there may be no enabled external display. The user session’s lid inhibitor has also gone away.

That sequence would explain why logind treated the laptop as undocked. I have yet to establish the cause of the disconnect during suspend. The [PCI rescan](Drivers%20and%20Firmware.md#thunderbolt-dock-enumeration) addresses enumeration after authorization. I would test logout with the lid closed independently of a hotplug test.

## Power Profiles Daemon Options

* [system76-power](https://github.com/pop-os/system76-power)
* [tuned](https://tuned-project.org/)
* [TLP](https://linrunner.de/tlp/)
* [power-profiles-daemon](https://gitlab.freedesktop.org/upower/power-profiles-daemon)

## Hardware Monitoring

* [smartmontools](https://www.smartmontools.org/)
* [thermal_daemon](https://github.com/intel/thermal_daemon) — Intel thermal management
* [hdparm](https://wiki.archlinux.org/title/Hdparm)
* [sdparm](https://sg.danny.cz/sg/sdparm.html)

## Power Tweaks Reference

* [Clear Linux Power Tweaks](https://github.com/clearlinux/clr-power-tweaks)

## auto-cpufreq

* [auto-cpufreq](https://github.com/AdnanHodzic/auto-cpufreq)
