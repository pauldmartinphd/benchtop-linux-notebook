# Bootloader and startup

[Notebook](../../README.md) · [System design](../README.md) · [Installation](../Installation/README.md) · [Kernel](../Kernel/README.md) · [Boot services and recovery](../System%20Core/Boot%20and%20Init.md)

There are two boot menus in an Agama installation. The first belongs to the installation medium. I changed the GRUB theme on that medium and verified it on [Build16.1](../../Test%20Results/Agama%20VM/Build16.1.md). After installation the firmware starts the installed system through shim and systemd-boot. I checked the firmware entry and the mounted EFI partition on [Build15.8](../../Test%20Results/Agama%20VM/Build15.8.md).

## From the firmware to the desktop

| Stage | Configuration or observation |
|---|---|
| UEFI | On the VM the DVD drive preceded the installed system in the firmware boot order. Leaving the ISO attached started the installer again. |
| Installed bootloader | The firmware entry read `Technicomp Boot Manager (systemd-boot)`. The EFI system partition was mounted at `/boot`. |
| Kernel command line | I checked both the entry that sdbootutil generated and the options the kernel actually received. |
| Initial RAM disk | On the encrypted installations the TPM unlocked the root volume before the switch to the installed system. The [password prompt](../System%20Core/Boot%20and%20Init.md#the-disk-prompt-and-restarts) can appear before the usual power management services start. |
| Graphical login | Plymouth displays the splash. GDM starts the login session. A failure at this point can leave a black display even though the rest of the system has started. |

## How I distribute kernel options

On [October 30](../../Build%20Log/2026-10-30.md) I moved the vendor options from image assembly into the settings package so that an update could change them on an installed machine. After [November 28](../../Build%20Log/2026-11-28.md) the package needed only `/usr/lib/kernel/cmdline.d/90-tcbl.conf`. The [migration record](../Installation/Development.md#moving-system-configuration-into-packages) explains why I initially supplied a second path.

I found two sources of duplicate options. On silversurfer, sdbootutil could read the same drop-in from both the running system and a different snapshot. I submitted [pull request 484](https://github.com/openSUSE/sdbootutil/pull/484) for that case. On the Agama VM the Benchtop options appeared once, but some options supplied by the installer appeared twice. The [December 5 checks](../../Build%20Log/2026-12-05.md) still showed the latter.

## Recovery and updates

On [December 3](../../Build%20Log/2026-12-03.md) I recovered silversurfer from a failure in the login session. The display alone gave me little indication of the cause. Removing one environment file restored the session. I recorded the journal evidence and the explanation I still need to test in [Boot and init](../System%20Core/Boot%20and%20Init.md#graphical-logins-only).

The available means of unlocking a disk depend on [how it was installed](../Security/Disk%20unlock.md). I also keep [snapshot rollback](../Storage/README.md#updates-and-rollback) separate from session recovery. A boot that passes the system checks can still leave me without a usable desktop.
