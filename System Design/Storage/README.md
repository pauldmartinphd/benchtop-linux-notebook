# Storage and updates

[Notebook](../../README.md) · [System design](../README.md) · [Installer](../Installation/README.md) · [Bootloader](../Bootloader/README.md) · [I/O](../Performance/Storage%20and%20IO.md)

On the Agama test installations I used a single Btrfs root with read-only snapshots. The EFI partition was mounted at `/boot`. I checked the actual mount options because the installer’s proposed layout and the final mount table can differ. In particular, the version of Agama I examined ignored the requested `compress=zstd:1` setting in the product file.

## Updates and rollback

I use `transactional-update` to prepare the next snapshot. I keep working on the running system until I restart it. If a new snapshot fails the initial checks, my [change to health-checker](../../Build%20Log/2026-10-06.md) makes the last snapshot that passed the default for the next boot. The check itself does not restart the workstation. I keep the unit settings with the [startup notes](../System%20Core/Boot%20and%20Init.md#auto-update-with-notify).

## Discard on encrypted storage

The Agama profile adds `discard` to the root entry in `/etc/crypttab` during `postPartitioning`, before the installer builds the initrd and enrolls the TPM. On [Build16.1](../../Test%20Results/Agama%20VM/Build16.1.md#discard-power-profiles-and-time-zone) I verified that LUKS passed discards and Btrfs selected `discard=async`. The TPM unlocked the disk again after a restart.

I chose that point in the installation because [changing crypttab after enrollment](../../Test%20Results/Agama%20VM/Build15.8.md#discard-through-luks) on Build15.8 required the disk password to update the PCR 15 prediction. The [October installation](../../Build%20Log/2026-10-26.md) used tik and had a separate problem with synchronous discard.

See [I/O scheduling and TRIM](../Performance/Storage%20and%20IO.md), [disk unlock](../Security/Disk%20unlock.md) and [removable media and filesystem support](../System%20Core/Filesystems.md).

## Arrays at installation

I would like to offer Btrfs RAID1 for the system and RAIDZ for data. The following restrictions describe the installer versions I evaluated.

- Btrfs RAID1 for the root: no openSUSE installer creates multi-device Btrfs. Agama creates MD RAID 0/1/5/6/10 from a profile but not from its interface, which only reuses existing arrays, and the EFI system partition cannot be on the array.
- RAIDZ for /home or data: no openSUSE installer supports ZFS. openSUSE leaves it out of the distribution, but builds and publishes it in the OBS `filesystems` project: `zfs`, `zfs-kmp-default`, `zfs-kmp-longterm`, and `zfs-ueficert`, which enrolls that project's Secure Boot certificate through MOK. ZFS's license (CDDL) permits redistribution. What is disputed is distributing the kernel module built against the GPL kernel: Canonical ships it prebuilt, the Software Freedom Conservancy and the FSF hold that it violates the GPL, and Debian ships only the source, built on the user's machine. Decided October 25: TCBL ships ZFS in repo-tcbl, as Ubuntu has for years. Pools are created after installation; see ZFS in repo-tcbl below.
- Btrfs RAID5/6 is not an alternative for data; the Btrfs documentation says not to use it in production.
- For data arrays now: Cockpit, in the admin pattern, creates MD RAID from its storage page after installation.

## Proposed ZFS packages

I would need a kernel module built for the kernel I distribute. These are the packaging and compatibility checks I would make before offering it.

- Build `zfs` in home:technicomp:benchtop, linked from the `filesystems` project as nmap is from openSUSE:Factory:NonFree, so that the KMP is built against the kernel TCBL installs (and kernel-lts once it replaces kernel-default) rather than whatever the `filesystems` repository last built against.
- Secure Boot: OBS signs the module with the home:technicomp key, so each machine enrolls that certificate once through MOK, the TCBL counterpart of `zfs-ueficert`. The custom kernel needs TCBL's key enrolled anyway, so one enrollment can cover both.
- Kernel support: OpenZFS supports a range of kernel versions, and a kernel newer than it supports leaves the KMP unbuildable. Building in the same project shows that before anything is published, and the LTS kernel makes it rare.
- Which pattern carries it: an optional set offered in the installer, so it is installed only where wanted.
- Pools, including a RAIDZ /home, are created after installation with `zpool`; no installer creates them, and Cockpit has no ZFS support of its own.
