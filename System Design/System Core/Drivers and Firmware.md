# Drivers and firmware

[Notebook](../../README.md) · [System services](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I distinguish the driver supplied by the kernel, the userspace tools that use it and the rules that give a user access to a device. For example, I verified on silversurfer that the PCI rescan service ran when I attached a [Thunderbolt dock](#thunderbolt-dock-enumeration). I investigated a separate [failure after resume](../../Build%20Log/2026-11-19.md) while docked.

The package commands below are working notes. I still need to reconcile the complete list with the repositories used by the installer.

## Goal

I want the base installation to cover the following hardware without requiring the user to assemble a separate set of drivers.

* Printers, Scanners, GPU, WiFi, Function Keys
* Proprietary drivers built-in
* Proprietary firmware built-in
* Optimus/Dynamic GPU support

## AMDGPU

### /etc/modprobe.d/amdgpu.conf

	# Force using of the amdgpu driver for Southern Islands (GCN 1.0+) and Sea
	# Islands (GCN 2.x) generations.
	options amdgpu si_support=1 cik_support=1
	options radeon si_support=0 cik_support=0

Note: amdgpu is already the default for these GPUs since kernel 6.19.  The 6.18 LTS kernel still defaults to radeon
[Link](https://github.com/CachyOS/CachyOS-Settings/blob/master/usr/lib/modprobe.d/amdgpu.conf)

## Video Codecs

Ensure hardware-accelerated decoding (VA-API / VDPAU) and all common software codecs are pre-installed.

### Hardware Acceleration

    # Intel (recent):
    sudo zypper install intel-media-driver     # iHD driver (Broadwell+)
    # Intel (legacy):
    sudo zypper install libva-intel-driver     # i965 driver (Sandy Bridge–Coffee Lake)
    # AMD (built into Mesa):
    # No additional packages needed; Mesa's radeonsi/RADV handle VA-API natively
    # NVIDIA:
    # NVDEC/NVENC provided by the proprietary driver

### Software Codecs (from Packman repo)

    sudo zypper install ffmpeg gstreamer-plugins-bad gstreamer-plugins-ugly gstreamer-plugins-libav
    sudo zypper install libavcodec-full        # All ffmpeg codecs including non-free (h264, h265, AAC)
    sudo zypper install x264 x265 libvpx libdav1d

Key codec coverage:

* **H.264/AVC** — Universal web video, Blu-ray (x264 encoder, openh264 decoder)
* **H.265/HEVC** — 4K streaming, modern cameras (x265 encoder)
* **VP9** — YouTube, WebRTC (libvpx)
* **AV1** — Open video codec; YouTube, Netflix (dav1d decoder, SVT-AV1 or rav1e encoder)
* **AAC** — Standard audio codec (fdkaac for high quality, or ffmpeg's built-in)
* **FLAC, Vorbis, Opus** — Open audio codecs (included in base gstreamer)
* **AC3/DTS** — Surround sound for movies (a52dec, libdca)

### Verification

    vainfo                    # Check VA-API support
    vdpauinfo                 # Check VDPAU support (NVIDIA)
    gst-inspect-1.0 | grep -i "264\|265\|av1\|vp9"   # Check GStreamer codec availability

## Image Formats

    sudo zypper install libjpeg-turbo libpng libtiff libwebp libheif libavif libraw libJXL

Key format coverage:

* **JPEG/JPEG XL** — Photo formats (libjpeg-turbo, libJXL)
* **PNG** — Lossless screenshots, graphics (libpng)
* **WebP** — Web images (libwebp)
* **HEIF/HEIC** — Apple photos format (libheif — requires HEVC decoder)
* **AVIF** — AV1-based image format (libavif)
* **TIFF** — Professional/scientific imaging (libtiff)
* **RAW** — Camera raw formats (libraw — covers CR2, NEF, ARW, DNG, etc.)
* **SVG** — Vector graphics (librsvg, built into GTK)
* **EXR** — HDR imaging (OpenEXR — needed by Blender, GIMP)

Verify Nautilus/Gwenview can generate thumbnails for all formats after installation.

## Hardware-Specific Tools

* [OpenRGB](https://openrgb.org/) — RGB lighting control
* [OpenRazer](https://openrazer.github.io/) — Razer peripheral support
* [linux-surface](https://github.com/linux-surface) — Microsoft Surface support
* [asus-linux](https://asus-linux.org/) — ASUS laptop support
* [MrChromebox](https://docs.mrchromebox.tech/) — Chromebook firmware
* [Asahi Linux](https://asahilinux.org/) — Apple Silicon support
* [t2linux](https://t2linux.org/) — Apple T2 Mac support

## Core Components

* OpenRGB-udev-rules
* rasdaemon

## OpenRGB SMBus Access

OpenRGB needs the /dev/i2c-* device nodes for RAM and motherboard lighting.  Load i2c-dev at boot, and give the device nodes to administrators (wheel) instead of the openrgb group, which has no members unless someone is added to it

### /etc/modules-load.d/i2c-dev.conf

	i2c-dev

### /etc/udev/rules.d/90-i2c-wheel.rules

	ACTION!="remove", SUBSYSTEM=="i2c-dev", RUN+="/usr/bin/setfacl -m g:wheel:rw $devnode"

Note: the rule has to sort after OpenSUSE's 60-openrgb.rules, whose `RUN=` assignment discards the RUN entries of earlier rules

## NTSYNC

Load the NTSYNC driver at boot, used with compatible wine/proton builds.  The module does not load on its own:

### /etc/modules-load.d/ntsync.conf

	ntsync

Note: the driver creates /dev/ntsync readable and writable by everyone, so no udev rule is needed.  Flatpak apps need device access to use it; Steam's Flatpak has it (--device=all)

See [NTSYNC Kernel Docs](https://docs.kernel.org/userspace-api/ntsync.html)
See [CachyOS Settings](https://github.com/CachyOS/CachyOS-Settings/blob/master/usr/lib/modules-load.d/ntsync.conf)

## Thunderbolt Dock Enumeration

A Thunderbolt or USB4 tunnel can be active before PCIe hotplug (`pciehp`) discovers all the devices behind it. I encountered this on [my dock](../../Personal/Thunderbolt%20dock.md). In `tc-benchtop-settings` I added a udev rule that starts `pci-rescan.service` after authorization. The service waits 0.5 seconds and rescans the PCI buses. I recorded the rule and the initrd change on [November 6](../../Build%20Log/2026-11-06.md).

### /usr/lib/udev/rules.d/90-thunderbolt-pci-rescan.rules

	ACTION=="add|change", SUBSYSTEM=="thunderbolt", ENV{DEVTYPE}=="thunderbolt_device", ATTR{authorized}=="1", RUN+="/usr/bin/systemctl --no-block start pci-rescan.service"

### /usr/lib/systemd/system/pci-rescan.service

	ExecStartPre=/usr/bin/sleep 0.5
	ExecStart=/bin/sh -c 'echo 1 > /sys/bus/pci/rescan'

AceLan Kao’s January 2026 kernel proposal used a 300 ms delay after tunnel activation when pciehp found nothing. Reviewers suspected PCIe runtime power management. I found no corresponding rescan in mainline 7.4-rc4 on [November 28](../../Build%20Log/2026-11-28.md). My userspace service scans every PCI bus. I can disable it with `systemctl mask pci-rescan.service`.

On silversurfer the service ran and the devices appeared, but my earlier local rule was also installed. I still need to [repeat the hotplug test](../../Personal/Thunderbolt%20dock.md#what-i-still-need-to-check) with only the packaged rule. The separate [disconnect during suspend](Power%20Management.md#closing-the-lid-while-docked) preceded the rescan.

I included the Thunderbolt driver in the initrd because openSUSE’s host-only dracut build had omitted it. That is one requirement for using a dock at the disk prompt. A device that needs a PCIe tunnel may still have to wait for boltd to authorize it after disk unlock. I need to test the keyboard and display at that prompt.

### /usr/lib/dracut/dracut.conf.d/90-thunderbolt.conf

	add_drivers+=" thunderbolt "

See [delayed-rescan patch v2](https://lkml.iu.edu/2601.2/08135.html)
See [CachyOS issue 1057](https://github.com/CachyOS/linux-cachyos/issues/1057) (AMD Phoenix: the tunnel's root port in runtime suspend)

## USB Device Emulation (raw-gadget)

raw-gadget lets userspace emulate USB devices — one I am developing, or a custom-class device — for host-side testing and software proxying.  The `raw_gadget` module is already in the image, along with the configfs and legacy gadget modules (`g_hid`, `g_ether`, `g_mass_storage`, `gadgetfs`, `libcomposite`).  Emulating a device without a USB Device Controller needs `dummy_hcd`, a software controller the stock kernel does not build; the custom kernel adds it (see [Build Configuration](../Build%20and%20Packaging/README.md#custom-kernel)).

Give `/dev/raw-gadget` to administrators (wheel), as with the i2c nodes.  The modules do not load on their own.

### /etc/modules-load.d/raw-gadget.conf

	raw_gadget
	dummy_hcd

### /etc/udev/rules.d/90-raw-gadget-wheel.rules

	ACTION!="remove", KERNEL=="raw-gadget", RUN+="/usr/bin/setfacl -m g:wheel:rw $devnode"

Note: dummy_hcd does not exist in the distribution kernel I checked ([proposed kernel change](../Kernel/README.md#usb-device-emulation)), so its modules-load line does nothing until then.  Any user of /dev/raw-gadget can present an arbitrary USB device to this machine, so the node is restricted to administrators rather than left open

## Firmware Flashing (flashrom)

flashrom is in the base set, for programming BIOS/UEFI/coreboot and SPI flash.  External USB programmers (CH341A, FT2232/FT232H, Dediprog, serprog boards) work through libusb and need only device permissions.  The internal programmer (the board's own flash) needs kernel changes that belong to the custom kernel — lockdown off, and the spi-intel driver kept off the flash controller (see [Build Configuration](../Build%20and%20Packaging/README.md#custom-kernel)).

Give the supported USB programmers to administrators (wheel).  FT2232-based programmers are bound by ftdi_sio as a serial port; detaching them lets flashrom's libftdi take them.  serprog boards appear as /dev/ttyUSB* or /dev/ttyACM* and use the dialout group.

### /etc/udev/rules.d/90-flashrom-wheel.rules

	# Illustrative ids: CH341A (WCH 1a86:5512), FT2232H (0403:6010), Dediprog
	# SF100 (0483:dada). Verify against the programmers actually used.
	SUBSYSTEM=="usb", ATTR{idVendor}=="1a86", ATTR{idProduct}=="5512", RUN+="/usr/bin/setfacl -m g:wheel:rw $devnode"
	SUBSYSTEM=="usb", ATTR{idVendor}=="0403", ATTR{idProduct}=="6010", RUN+="/usr/bin/setfacl -m g:wheel:rw $devnode"
	SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="dada", RUN+="/usr/bin/setfacl -m g:wheel:rw $devnode"

### /etc/modprobe.d/spi-intel.conf (custom kernel)

	# Keep the kernel from binding the PCH SPI flash controller, so flashrom can
	# reach it. Gives up the kernel's MTD access and write-protection enforcement
	# for the onboard flash.
	blacklist spi_intel_pci

Note: the internal programmer stays blocked by kernel lockdown under the current kernel configuration ([kernel design](../Kernel/README.md#firmware-programmers)), so the blacklist only matters from that kernel on.  `/dev/mem` and `/dev/port` are already built in (CONFIG_DEVMEM, CONFIG_DEVPORT)

## Hardware Support Rules from Other Projects

tc-benchtop-settings carries udev rules copied unchanged from other projects, for hardware that needs access or power settings out of the box: game controllers and VR headsets (game-devices-udev); Framework Laptop 16 modules, the HORIPAD STEAM controller, Wooting keyboards and the Apple SuperDrive (Universal Blue); and HDA power saving off on AC power, NVIDIA runtime power management and /dev/cpu_dma_latency for the audio group (CachyOS).  They give devices to the user at the seat (uaccess) or to a group, never to everyone, and set nothing that a 90-tcbl- rule sets.  The settings repository's [UPSTREAM.md](https://github.com/TechnicompLabs/benchtop-settings/blob/main/UPSTREAM.md) lists them, the rules reviewed and left out with the reasons (device nodes open to everyone, rules that systemd or the kernel already covers, and CachyOS's system policy), and how scripts/check-upstream reports upstream changes

## Wireless Regulatory Domain

The kernel applies a country's wireless rules (channels and transmit power, which open up 5 and 6 GHz) only from the signed regulatory database, and the image had none, so every machine stayed in the restrictive world domain.  tc-benchtop-settings now requires wireless-regdb, and carries iw-setregdomain, which sets the domain to the country of the timezone when a wireless device appears

### /etc/sysconfig/regdomain (only to override the timezone)

	COUNTRY=US

Note: OpenSUSE's kernel accepts only a signed database (CONFIG_CFG80211_REQUIRE_SIGNED_REGDB).  The domain follows the timezone when the device appears, so a changed timezone applies from the next boot.  CachyOS's fork of iw-setregdomain also reacts to timezone changes, but calls /usr/bin/iw, where OpenSUSE installs /usr/sbin/iw

## Monitoring Services

### Log Monitoring

On OpenSUSE only root and the members of systemd-journal read the whole system journal.  Upstream systemd also gives read access to the wheel and adm groups (ACLs in its tmpfiles.d/systemd.conf), but OpenSUSE builds systemd with -Dadm-group=false -Dwheel-group=false.  Benchtop restores the wheel ACLs with upstream's own lines, unchanged, in 90-tcbl-journal-wheel.conf (benchtop-settings), so administrators read the system journal without sudo, as they use dumpcap and the SMBus devices.  This covers anyone made an administrator later.  The ACLs are set at boot; on a system installed before the change, journal files archived before that boot stay readable only by root and systemd-journal until they rotate out

Checked on silversurfer (November 28, 2026, tc-benchtop-settings 0.1.0-44.1): journalctl -b as an administrator, without sudo, shows the system's messages (systemd, irqbalance, tailscaled) and no hint about groups

### Core Dumps

#### /etc/tmpfiles.d/30-coredump.conf

	# Override coredump cleanup age from 2w (systemd default) to 3d
	e /var/lib/systemd/coredump - - - 3d

[Link](https://github.com/CachyOS/CachyOS-Settings/blob/master/usr/lib/tmpfiles.d/coredump.conf)

### Kernel Crash Logs (pstore)

#### /etc/modprobe.d/pstore.conf

	# Keep the kernel log of a crash across the reboot
	options efi_pstore pstore_disable=0

OpenSUSE's kernel builds the UEFI backend of pstore switched off.  At an oops or panic the kernel writes the end of its log into UEFI variables, and at the next boot systemd-pstore moves it to /var/lib/systemd/pstore.  To test on a spare machine: `echo c | sudo tee /proc/sysrq-trigger`, then check /var/lib/systemd/pstore after the reboot

### Hardware Monitoring

smartd is on out of the box: OpenSUSE's 95-default-SUSE.preset enables smartd.service, which watches every disk (DEVICESCAN).  rasdaemon is on from the first boot: 85-tcbl.preset enables rasdaemon.service, which OpenSUSE's presets leave off.  It records machine-check exceptions, PCIe AER, memory (EDAC) and disk errors in /var/lib/rasdaemon, and `ras-mc-ctl --summary` and `ras-mc-ctl --errors` read them.  Memory errors are reported only on machines with ECC memory; machine checks and PCIe errors are reported on all of them

### Performance Monitoring Tools

* htop
* iotop-c
* nvtop
* iftop
* nethogs
* ss
* powertop
* atop
