# Agama installation tests

[Test results](../README.md) · [Raw data](../Raw%20Data/README.md) · [Notebook](../../README.md) · [Installer](../../System%20Design/Installation/README.md) · [First installation](Build15.8.md) · [Second installation](Build16.1.md)

On December 4 I installed Benchtop twice in the same virtual machine. I used the [first installation](Build15.8.md) to identify differences between the configuration and the installed system. I used the [second installation](Build16.1.md) to check the changes on the same virtual disk and after a restart. The build log records the work on [December 4](../../Build%20Log/2026-12-04.md) and [December 5](../../Build%20Log/2026-12-05.md).

| Check | Build15.8 | Build16.1 |
|---|---|---|
| Disk unlock | TPM unlocked the root at boot | TPM unlocked the root at both starts |
| Discard through LUKS | I changed `crypttab` and rebuilt the initrd to test it | The installation profile applied the option. Btrfs mounted with `discard=async`. |
| Power profiles | SELinux prevented `tuned-ppd` from writing its log | Both services ran with the corrected log directory label |
| Time zone | Agama proposed Europe/Berlin with US English and a US keyboard | Agama displayed UTC. GNOME selected `America/New_York` after login. |
| Local discovery | Two mDNS responders | Only Avahi listened on port 5353 |

The machine was an emulated x86_64 PC in UTM on an Apple Silicon Mac (QEMU without acceleration, Q35, UEFI with Secure Boot, a TPM 2.0 device, 4 cores, 8 GiB, a 64 GiB disk). It was deleted on December 5, so the disk, its key slots and the TPM that these files describe no longer exist. The output is unchanged except that terminal color codes and carriage returns are removed, and the test account's password, which one file had echoed, is replaced by a marker.

## First installation (installer Build15.8, December 4)

| Script | Output | What it does |
|---|---|---|
| [`vm-diag.sh`](vm-diag.sh) | [`vm-diag.txt`](../Raw%20Data/Agama%20VM/vm-diag.txt) | The first checks of the installed system. Reads only. |
| [`vm-diag2.sh`](vm-diag2.sh) | [`vm-diag2.txt`](../Raw%20Data/Agama%20VM/vm-diag2.txt) | tuned and tuned-ppd, the key slots' key derivation, how the installer formatted the disk, the repository file, discard as installed, the smart card and polkit at the login, the firmware's boot order. Reads only. |
| [`vm-diag3.sh`](vm-diag3.sh) | [`vm-diag3.txt`](../Raw%20Data/Agama%20VM/vm-diag3.txt) | Discard after the crypttab change and the restart, why tuned-ppd cannot write its log, location and time zone. Reads only. |
| [`vm-diag4.sh`](vm-diag4.sh) | [`vm-diag4.txt`](../Raw%20Data/Agama%20VM/vm-diag4.txt) | The label of `/var/log/tuned`, hwclock and `/etc/adjtime`, the first start's prediction messages. Reads only. |
| [`vm-discard-test.sh`](vm-discard-test.sh) | [`vm-discard-test.txt`](../Raw%20Data/Agama%20VM/vm-discard-test.txt), [`vm-discard-after.txt`](../Raw%20Data/Agama%20VM/vm-discard-after.txt) | A test that changes the VM: `discard` in `/etc/crypttab` and a new initrd. The second file is the state after the restart. |
| [`vm-tuned-test.sh`](vm-tuned-test.sh) | [`vm-tuned-test.txt`](../Raw%20Data/Agama%20VM/vm-tuned-test.txt) | Reads, then a test that changes the VM: a tmpfiles.d line for `/var/log/tuned`. |
| | [`vm-location.txt`](../Raw%20Data/Agama%20VM/vm-location.txt) | The location settings and GeoClue's version, from commands typed by hand. |
| | [`vm-failed.txt`](../Raw%20Data/Agama%20VM/vm-failed.txt) | `systemctl --failed` after the discard test: the prediction update had failed. |
| | [`vm-cryptsetup.txt`](../Raw%20Data/Agama%20VM/vm-cryptsetup.txt) | cryptsetup's compiled-in defaults (PBKDF2 for LUKS2). |

## Second installation (installer Build16.1, installed December 4, checked December 5)

| Script | Output | What it does |
|---|---|---|
| [`vm2-check.sh`](vm2-check.sh) | [`vm2-check.txt`](../Raw%20Data/Agama%20VM/vm2-check.txt) | The checks of the second installation: discard, the TPM, the time zone, tuned, the firewall, mDNS, SELinux. Reads only. |
| [`vm2-check2.sh`](vm2-check2.sh) | [`vm2-check2.txt`](../Raw%20Data/Agama%20VM/vm2-check2.txt) | Follow-up: sshd, polkit, the applications that failed at the login, hwclock, the console greeting, labels. Reads only. |

I enabled sshd and opened `ssh` in the `public` zone to run [`vm2-check.sh`](vm2-check.sh). I recorded [the original settings and the changes](Build16.1.md#firewall-and-discovery) separately.
