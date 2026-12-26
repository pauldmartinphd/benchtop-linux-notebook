# Hibernation and Secure Boot

[Notebook](../../README.md) · [Kernel](README.md) · [Power management](../System%20Core/Power%20Management.md) · [Storage](../Storage/README.md)

I want the system to resume from disk with Secure Boot enabled. On the Tumbleweed kernel I examined, Secure Boot also enabled lockdown, which prevented hibernation. I prefer to use an upstream implementation that can authenticate the saved image while keeping lockdown enabled. My [November 8 notes](../../Build%20Log/2026-11-08.md) describe a proposal under review.

## Upstream proposal as of November 8

- Upstream route, preferred if it lands (November 8, 2026): Matthew Garrett's patch set lets a locked-down kernel hibernate, so openSUSE's own kernel, lockdown included, could hibernate and the custom-kernel route below would not be needed for this. The kernel signs the hibernation image with a key it creates in the TPM and keeps from user space. To stop an older kernel from reaching that key, the boot stub extends PCR 5 with a marker before the firmware caps PCR 5 at ExitBootServices, and the key's creation is proved by a TPM-signed audit of the session. Reported in LWN, "Locking down hibernation for the winter" (Daroc Alden, November 6, 2026). Status: first version, reviewed; a second version is needed. Track it into mainline and then into Tumbleweed's kernel.
- It needs firmware that caps PCR 5; James Bottomley noted that his 2019 Dell XPS 13 does not. To check on silversurfer: whether the firmware's event log has the ExitBootServices events in PCR 5 (`sudo tpm2_eventlog /sys/kernel/security/tpm0/binary_bios_measurements`).
- Consequence for TCBL, inferred and not tested: sdbootutil's pcrlock policy, which an Agama installation has from the start, does not cover PCR 5 (on silversurfer, installed by tik, it was dropped: "PCRs 5 dropped from the policy (component mapping)", November 15, 2026), so the marker may not matter for disks enrolled by sdbootutil. Check which PCRs the policy covers when the patch reaches Tumbleweed.

## Alternative considered for a Benchtop kernel

I also examined the following alternative. It would change which protections apply at boot. It remains a design note. I have no hibernation result for this configuration.

- openSUSE's kernels lock themselves down whenever they boot with Secure Boot (a SUSE patch, `CONFIG_LOCK_DOWN_IN_EFI_SECURE_BOOT`), and a locked-down kernel refuses to hibernate. Upstream has no such trigger. Build the TCBL kernel without it, and sign it with TCBL's own key, enrolled once per machine through MOK.
- Module and kexec signatures stay enforced without lockdown. With Secure Boot on, the upstream IMA architecture policy (`CONFIG_IMA_ARCH_POLICY`, already on in openSUSE's config) requires signed modules and kexec images and refuses the older `kexec_load` call, which cannot be signature-checked. `CONFIG_STRICT_DEVMEM` and `CONFIG_IO_STRICT_DEVMEM` are on as well. The rest of what lockdown blocks, such as MSR writes, direct I/O port and PCI access, ACPI table overrides and full debugfs access, is allowed unless the setting below turns lockdown on.
- Setting toggle: hibernation (no lockdown, the default) or lockdown. The setting raises lockdown early in the initrd by writing `integrity` to `/sys/kernel/security/lockdown`, with no kernel command line flag. It has to run before systemd looks for a hibernation image, so that a locked-down boot never resumes one. Root can turn the setting off for the next boot, so unlike openSUSE's automatic lockdown it protects only the running kernel.

## Storage and resume tests

I would need to check storage allocation and resume under either design. The TPM observations below concern disk unlock during an ordinary boot.

- Hibernation swap: a swap file sized to RAM, in its own Btrfs subvolume on the encrypted root (`btrfs filesystem mkswapfile`; a subvolume that holds a swap file cannot be snapshotted). zram stays the everyday swap at the higher priority; systemd ignores zram when it picks the swap to hibernate to.
- Resume: systemd stores the swap file's location in the `HibernateLocation` EFI variable and resumes from it in the initrd once the TPM has unlocked the disk, so no `resume=` flag is needed.
- TPM: an Agama installation enrolls the disk through sdbootutil, whose pcrlock policy requests PCRs 4, 7 and 9 (the VM, December 5; PCR 4 was not bound there); and shim records in PCR 7 the certificate that verified each image it checks. A kernel signed with TCBL's key instead of openSUSE's changes PCR 7, so the seal has to be updated when a system switches kernels. Check whether sdbootutil's prediction handles that; if not, that boot asks for the disk password (on a tik installation, the recovery key).
- Test on hardware that hibernation still succeeds when zram is well filled. See ZRAM Hibernate in [Memory Management](../Performance/Memory%20Management.md#zram-hibernate).
