# Agama installations in a virtual machine, December 2026

The scripts that checked the two test installations of the Agama installer, and their output as it came back. What the results mean is in [Build Configuration](../../Build%20Configuration.md), "Move to Agama", items 11 and 12, and in the [build log](../../Build%20Log/README.md) of December 4 and 5.

The machine was an emulated x86_64 PC in UTM on an Apple Silicon Mac (QEMU without acceleration, Q35, UEFI with Secure Boot, a TPM 2.0 device, 4 cores, 8 GiB, a 64 GiB disk). It was deleted on December 5, so the disk, its key slots and the TPM that these files describe no longer exist. The output is unchanged except that terminal color codes and carriage returns are removed, and the test account's password, which one file had echoed, is replaced by a marker.

## First installation (installer Build15.8, December 4)

| Script | Output | What it does |
|---|---|---|
| `vm-diag.sh` | `vm-diag.txt` | The first checks of the installed system. Reads only. |
| `vm-diag2.sh` | `vm-diag2.txt` | tuned and tuned-ppd, the key slots' key derivation, how the installer formatted the disk, the repository file, discard as installed, the smart card and polkit at the login, the firmware's boot order. Reads only. |
| `vm-diag3.sh` | `vm-diag3.txt` | Discard after the crypttab change and the restart, why tuned-ppd cannot write its log, location and time zone. Reads only. |
| `vm-diag4.sh` | `vm-diag4.txt` | The label of `/var/log/tuned`, hwclock and `/etc/adjtime`, the first start's prediction messages. Reads only. |
| `vm-discard-test.sh` | `vm-discard-test.txt`, `vm-discard-after.txt` | A test that changes the VM: `discard` in `/etc/crypttab` and a new initrd. The second file is the state after the restart. |
| `vm-tuned-test.sh` | `vm-tuned-test.txt` | Reads, then a test that changes the VM: a tmpfiles.d line for `/var/log/tuned`. |
| | `vm-location.txt` | The location settings and GeoClue's version, from commands typed by hand. |
| | `vm-failed.txt` | `systemctl --failed` after the discard test: the prediction update had failed. |
| | `vm-cryptsetup.txt` | cryptsetup's compiled-in defaults (PBKDF2 for LUKS2). |

## Second installation (installer Build16.1, installed December 4, checked December 5)

| Script | Output | What it does |
|---|---|---|
| `vm2-check.sh` | `vm2-check.txt` | The checks of the second installation: discard, the TPM, the time zone, tuned, the firewall, mDNS, SELinux. Reads only. |
| `vm2-check2.sh` | `vm2-check2.txt` | Follow-up: sshd, polkit, the applications that failed at the login, hwclock, the console greeting, labels. Reads only. |

`ssh` was open in the `public` zone when `vm2-check.sh` ran, and sshd enabled, both by hand for the check; the installation leaves both closed.
