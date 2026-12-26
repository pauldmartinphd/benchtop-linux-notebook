# Disk unlock and recovery

[Notebook](../../README.md) · [Security](README.md) · [Bootloader](../Bootloader/README.md) · [Storage](../Storage/README.md)

I keep the installation method with the recovery record because it determines which credentials are available. On the older tik installations the installer generated a recovery key in TPM mode. On the [Agama installations](../Installation/README.md#disk-and-account-setup) I chose encryption, set a disk password and selected the TPM. Agama did not issue the separate tik recovery key.

## Evidence from the test installations

On [Build15.8](../../Test%20Results/Agama%20VM/Build15.8.md) I found both a password slot and a TPM slot. On [Build16.1](../../Test%20Results/Agama%20VM/Build16.1.md) I observed automatic unlock on both starts. A successful unlock by itself tells me little about which measurements the policy used. In each VM installation the requested PCR list included PCR 4, but the resulting policy omitted it.

## Firmware changes

- fwupd's UEFI dbx and system firmware updates change the PCRs that the disk key is sealed to (fwupd marks them "Full disk encryption secrets may be invalidated when updating"); on silversurfer the updates of October 26, 2026 made every later boot ask for the recovery key. GNOME Software offers such updates to users.
- To find out: whether sdbootutil or systemd-pcrlock can predict a dbx or firmware update before the reboot that applies it, and if not, what TCBL should do: re-authorize the policy with the recovery PIN after the update (`sdbootutil update-predictions`), warn the user in GNOME Software before it installs one, or hold such updates until the user chooses. Depends on every system having a recovery PIN that sdbootutil can use (report 6).

## Recovery credentials

The following notes record an earlier proposal for tik and open questions about the Agama installation. The enrollment commands refer to the individual configurations described here.

- This records an idea, not a decision. It was written for tik, which generated a recovery key in TPM mode and showed it once; the idea was to have part of it typed back before continuing. Agama creates no recovery key: the disk gets a password and, when chosen, the TPM.
- Open for Agama installations: the VM shows no recovery PIN that sdbootutil can reach (December 5), and on silversurfer a missing PIN kept `update-predictions` from re-authorizing the policy (December 4). How the policy is re-authorized after a PCR change that was not predicted, and whether TCBL should add a recovery key after installation, is to be found out (see the firmware discussion above). On a tik installation such as silversurfer the recovery key is also the recovery PIN (read in tik 1.5.1 and sdbootutil's source, not confirmed on a machine).
- On an installed system: `sdbootutil enroll --method=password --ask-pw` adds a passphrase, and `sdbootutil unenroll --method=recovery-key` followed by `sdbootutil enroll --method=recovery-key` replaces the recovery key. sdbootutil unlocks through the TPM to authorize both.
