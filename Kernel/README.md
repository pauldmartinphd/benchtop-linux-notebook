# Kernel

[Notebook](../README.md) · [Bootloader](../Bootloader/README.md) · [Hibernation](Hibernation.md) · [Performance](../Performance/README.md)

I use Tumbleweed’s `kernel-default` in the alpha. My reasons for considering a separate kernel are the drivers I need and the [linux-surface](https://github.com/linux-surface) patches. I have yet to select the complete patch set or decide how to maintain it as Tumbleweed changes. The [release plan](../System%20Core/Distro%20Vision.md) calls for an upstream LTS kernel.

## Settings and build choices

| Question | Where I recorded the evidence |
|---|---|
| What can I change on the installed kernel? | [Preemption, interrupts and runtime settings](../Performance/Kernel%20Tuning.md) and [boot options](../Bootloader/README.md#how-i-distribute-kernel-options) |
| Which drivers and interfaces does the distribution supply? | [Device support](../System%20Core/Drivers%20and%20Firmware.md), [openSUSE integration](../OpenSUSE/OpenSUSE%20Configuration.md) and the requirements below |
| Can a machine resume under Secure Boot? | [Hibernation](Hibernation.md), [disk unlock](../Security/Disk%20unlock.md) and [memory management](../Performance/Memory%20Management.md#zram-hibernate) |
| Does a change improve interactive performance? | [Proposed measurements](../Performance/Benchmarking.md) of scheduling delay, frame times, input latency and throughput |

For example, setting `preempt=full` on the existing kernel and building a kernel with PREEMPT_RT are two different experiments. I can test the first without carrying an additional kernel package. I need a separate build for options the distribution kernel omits.

## Hardware support under consideration

### USB device emulation

- `raw-gadget` (`CONFIG_USB_RAW_GADGET`) lets userspace emulate arbitrary USB devices. openSUSE builds it as a module, and it is already installed (kernel-default), along with the configfs and legacy gadget modules (`g_hid`, `g_ether`, `g_mass_storage`, the `usb_f_*` functions, `gadgetfs`, `libcomposite`). There is no separate kernel-default-extra in Tumbleweed; kernel-default carries them.
- What is missing is a controller to bind to. A desktop or laptop has host ports, not a USB Device Controller, so raw-gadget and the configfs gadgets have nothing to attach to. The physical UDCs in kernel-default (`dwc3`, `musb_hdrc`, `pch_udc`) only matter where the board firmware exposes a peripheral or OTG controller, which is uncommon on x86.
- `dummy_hcd` (`CONFIG_USB_DUMMY_HCD`) is the virtual controller that removes the hardware requirement: it emulates a host and a device controller in software on the same machine, so a gadget can be emulated and used locally. openSUSE does not build it at any level, so I would build it as `CONFIG_USB_DUMMY_HCD=m`.
- Permissions and on-demand loading of `/dev/raw-gadget` are in [Drivers and Firmware](../System%20Core/Drivers%20and%20Firmware.md#usb-device-emulation-raw-gadget).

### Firmware programmers

- `flashrom` is in the base set. It works now with external USB programmers; the internal programmer, the board's own SPI flash, is blocked by two kernel defaults.
- Kernel lockdown: openSUSE raises integrity lockdown under Secure Boot (`CONFIG_LOCK_DOWN_IN_EFI_SECURE_BOOT`, see [Hibernation](Hibernation.md)), which blocks `/dev/mem`, `/dev/port` and `ioperm`/`iopl`. The internal programmer needs those, so on the current system flashrom cannot reach the onboard flash. Building the kernel without that trigger, one alternative I considered for hibernation, restores the access; `CONFIG_DEVMEM` and `CONFIG_DEVPORT` are already on.
- The spi-intel driver: `CONFIG_SPI_INTEL_PCI=m` binds the PCH flash controller at `00:1f.5` and routes flashrom through the kernel MTD device, which drops flash-descriptor regions, protected-range handling and write-protection control; with `CONFIG_IO_STRICT_DEVMEM=y` its MMIO is also closed to `/dev/mem`. Keep the module from auto-binding (a modprobe blacklist, in [Drivers and Firmware](../System%20Core/Drivers%20and%20Firmware.md#firmware-flashing-flashrom)), or unbind it before flashing.
- `CONFIG_STRICT_DEVMEM=y` is on, but it still allows device (non-RAM) memory through `/dev/mem`, so it is not itself the blocker and the old `iomem=relaxed` workaround is not needed.

### IOMMU defaults

I recorded these choices for a prospective kernel on [October 6](../Build%20Log/2026-10-06.md). The boot parameter and the compiled default serve the same purpose in the first case.

- Keep upstream's `CONFIG_INTEL_IOMMU_DEFAULT_ON=y`, which openSUSE's config turns off, and then drop `intel_iommu=on` from the kernel command line (`90-tcbl.conf` in tc-benchtop-settings).
- Keep openSUSE's `CONFIG_IOMMU_DEFAULT_PASSTHROUGH=y` (upstream's x86 default is `CONFIG_IOMMU_DEFAULT_DMA_LAZY`). This is what `iommu=pt` sets: devices inside the machine get unrestricted DMA, and devices behind ports the firmware marks as external (Thunderbolt, USB4) are always translated.

## Diagnostic display

I considered including a QR code with the panic trace on [November 13](../Build%20Log/2026-11-13.md). Before adding a decoder I would check that I can see and capture the display on the hardware I use.

- This records an idea, not a decision.  Fedora 42 shows a QR code with the kernel's error trace when the kernel panics (drm_panic), and Fedora 45 adds a web page that decodes it on the phone that scans it, explains it, and opens a pre-filled bug report ([Fedora change DrmPanicFrontend](https://fedoraproject.org/wiki/Changes/DrmPanicFrontend); the decoding happens in the browser, and the trace is not sent to the server).
- openSUSE's kernel (7.3.3, November 13, 2026) has the panic screen (`CONFIG_DRM_PANIC=y`) showing the last kernel messages (`CONFIG_DRM_PANIC_SCREEN="kmsg"`), but no QR code, which needs Rust in the kernel (`CONFIG_DRM_PANIC_SCREEN_QR_CODE`, with the decoding page's address in `CONFIG_DRM_PANIC_SCREEN_QR_CODE_URL`).  So it would come with the TCBL kernel.
- The page is AGPL-3.0 (<https://github.com/JoseExposito/drm-panic-frontend>), a static site whose bug-tracker link is set when it is built, so TCBL could host its own copy pointing at TCBL's issue tracker.
- Whether amdgpu draws the panic screen on silversurfer is not checked.  With `kernel.panic=5`, the screen stays for 5 seconds before the restart.
