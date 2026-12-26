# Installing Benchtop with Agama

[Notebook](../../README.md) · [System design](../README.md) · [Build](../Build%20and%20Packaging/README.md) · [Bootloader](../Bootloader/README.md) · [Storage](../Storage/README.md) · [Test results](../../Test%20Results/Agama%20VM/README.md)

I use Agama’s network installer. The ISO contains the product definition, the settings profile and the public key for my build project. Agama downloads the selected packages at installation time. I can change the packages independently of the ISO, but I need access to both repositories during installation.

[Published installer images](https://download.opensuse.org/repositories/home:/technicomp:/benchtop:/installer/images/iso/) · [Installer sources](https://github.com/TechnicompLabs/benchtop-installer) · [Development history](Development.md)

## Product and settings

| Component | What it controls |
|---|---|
| `tcbl.yaml` in `agama-products-tcbl` | The TCBL product, Tumbleweed repositories, required base pattern, optional admin and languages patterns, and proposed disk layout |
| `/autoinst.json` | Adds `repo-tcbl` at priority 90 and selects required packages only |
| `inst.install=0` in the initrd | Loads the profile and waits for the user to review the installation |
| `tc-benchtop-build-key` | Supplies the public key used for the Benchtop repository |

I chose the online configuration on [November 28](../../Build%20Log/2026-11-28.md). I had also prepared an offline medium. I could build the installer image, but the [November 28 test](Development.md#first-build-results) showed that I could not compose the offline product directly from the released snapshot.

## Disk and account setup

The profile uses a single read-only Btrfs root with subvolumes and an EFI system partition mounted at `/boot`. The provisional minimum root size of 32 GiB is an installer constraint. My [hardware baseline](../../README.md#supported-hardware-baseline) calls for at least 256 GB of storage. I used a 64 GiB virtual disk to test installation.

Disk encryption is optional and initially off. When I select encryption, Agama requires a password. I can also enroll the TPM. The installer creates the first user as an administrator in `wheel` and leaves the root account locked. The [disk unlock notes](../Security/Disk%20unlock.md) distinguish the password from the recovery key issued by the older tik installer.

## What I tested

| Installer | Extent of test |
|---|---|
| [Build15.1](Development.md#preview-of-build151) | I booted to the installation summary under emulation on November 28. I stopped before installing. |
| [Build15.8](../../Test%20Results/Agama%20VM/Build15.8.md) | I completed the first installation on December 4. I checked the resulting system and tested changes to discard and the log directory used by tuned. |
| [Build16.1](../../Test%20Results/Agama%20VM/Build16.1.md) | I installed again on the same virtual machine. On December 5 I verified the changes on a fresh installation and checked the system after a restart. |

These installations succeeded. I kept the [scripts and output](../../Test%20Results/Agama%20VM/README.md) because the product definition alone did not tell me which settings reached the installed system. For example, Agama displayed UTC during installation and GNOME selected US Eastern time after I logged in, as configured.

## Existing installations

Until [December 5](../../Build%20Log/2026-12-05.md) I distributed a live, self-installing KIWI image. The tik installer copied the image with `systemd-repart`, encrypted the root as it wrote it and enrolled a recovery key and the TPM. The medium worked offline. Its configuration and modules remain in the installer repository before `728fd24`, and the OEM image description remains in `benchtop-image`.

I kept silversurfer on that installation. It uses the same package repositories, but its original disk layout and key enrollment reflect the installer that created them. I selected wolverine for the first hardware installation with Agama in the December 5 plan.
