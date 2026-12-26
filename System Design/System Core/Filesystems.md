# Filesystem support

[Notebook](../../README.md) · [System services](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I use [Btrfs snapshots](../Storage/README.md) for the base system. I selected exFAT for moving data between operating systems and am evaluating ZFS for arrays. I keep the proposed hierarchy below to explain the original design. The [Agama results](../../Test%20Results/Agama%20VM/Build15.8.md) show the layout I installed.

## Proposed filesystem hierarchy

```text
/boot
/etc/ - /config/
/home
/media/ - /external/
/runtime/
  /dev/ - /runtime/device/
  /proc/ -/runtime/status/
  /run/ - /runtime/ipc/
  /sys/ - /runtime/interface/
  /tmp - /runtime/temp/ (tmpfs)
/software/
  /usr/ - /software/base/
/srv/ - /served/
/var/ - /state/
```


## Base filesystem

I also considered bcachefs and Stratis. The earlier `/nix/` mapping belonged to the [NixOS proposal](../../Reference/NixOS-Based%20Distro%20Build%20Plan.md).

## Removable Drives

My preferred format is exFAT when I need to use the same drive on several operating systems.

## Arrays

I would like to support ZFS for arrays. The [packaging plan](../Storage/README.md#proposed-zfs-packages) covers kernel compatibility and the installer limitations.

* https://www.poolsman.com/

## FUSE Filesystem Support

    # Note: Original used dnf (Fedora). OpenSUSE equivalents below.
    # Some packages may have different names or require OBS repos.
    sudo zypper install dmg2img simg2img fuse-exfat exfat-utils squashfuse squashfs-tools fuse-sshfs fuse-dislocker fuse-encfs
    # zfs-fuse: Use OpenZFS native packages from OBS instead (see OpenSUSE Configuration)
    # fuse-afp: May need OBS — consider afpfs-ng
    # fuse9p: Rarely needed outside QEMU; skip unless required

Formats to cover or investigate:

* NTFS (FUSE)
* EXFAT (FUSE)
* FAT32 (FUSE)
* HFS+ (FUSE)
* APFS (FUSE — https://github.com/linux-apfs)
* Android Adoptable Storage (https://nelenkov.blogspot.com/2015/06/decrypting-android-m-adopted-storage.html)
* Samsung Encrypted SD Card ?
* BitLocker ?
* FileVault ?
* ReFS ?

## Compression Format Support

    # Note: Original used dnf (Fedora). OpenSUSE equivalents:
    sudo zypper install cabextract lha arj lzip unrar pax p7zip p7zip-full sharutils xz
    # xar, xdms, unace: May require OBS Packman repo
    # unzix: Extremely niche (ZIX format) — skip unless needed

## Partitioning Tools

* Cockpit
* YAST
* KDE Partition Manager
