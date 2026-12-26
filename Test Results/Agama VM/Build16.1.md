# Build16.1 on December 4 and 5, 2026

[Notebook](../../README.md) · [Agama](../../System%20Design/Installation/README.md) · [Scripts and output](README.md) · [Build15.8](Build15.8.md)

I installed Build16.1 over the previous installation on the same virtual disk. The installation took about 62 minutes. The TPM unlocked the disk at the first boot and again after I restarted the VM. I verified discard through LUKS and the correction to the label on the tuned log directory.

Agama showed UTC as the default. After login GNOME selected the local time zone as configured. The [second set of checks](../Raw%20Data/Agama%20VM/vm2-check2.txt) helped distinguish the installation defaults from the changes I made to collect the results over SSH.

## Installation and first boot

I again selected encryption and “Use the TPM”. This time the installer’s boot menu had the Technicomp theme and Agama’s overview showed “UTC timezone” before I made a selection.

After “Installation complete”, UTM refused to eject the medium (“is locked and force was not specified”). I tried again after selecting “Reboot”. UTM ejected the medium, but the installer stopped on read errors. I reset the VM and it booted from disk.

I selected “Technicomp Benchtop Linux 20261204 (Initial Installation)”. The splash screen displayed the Technicomp logo. The system reached the login screen in about four minutes without asking for a disk password. For one to two minutes I saw the console prompt and “Welcome to openSUSE Tumbleweed 20261204”. I [traced the greeting to the release package](#follow-up-checks) the next day. I have yet to check whether the console is visible on physical hardware.

The login screen showed December 5 at 1:15 a.m. UTC. About a minute after login the clock read December 4 at 8:17 p.m. Eastern. GNOME had selected the local time zone automatically. The desktop used the navy board background.

## Restart and disk unlock

I restarted the VM on December 5 and ran [`vm2-check.sh`](vm2-check.sh) over SSH. The [results](../Raw%20Data/Agama%20VM/vm2-check.txt) confirmed a second TPM unlock. PCR 15 measured as predicted. PCRs 7 and 9 had two values each. Neither boot left any failed units in `systemctl --failed`.

As on [Build15.8](Build15.8.md#tpm-policy), the policy requested PCR 4 and then omitted it. I found “no component matches the event log” and “PCRs 4 dropped from the policy”. The firmware still listed an entry ahead of the one used to boot. On the first installation that entry had been the DVD drive.

Both key slots used PBKDF2. Setting `pbkd_function: argon2id` in `tcbl.yaml` had no effect in this installation with Agama 25.

## Discard, power profiles and time zone

| Check | Result |
|---|---|
| Installer script | Agama logged “1 scripts to run in group postPartitioning”. The crypttab entry was `root UUID=… none x-initrd.attach,discard,tpm2-device=auto,tpm2-measure-pcr=yes`. The script inserted `discard` before sdbootutil added its options. |
| Encrypted device | On first boot `lsblk -D` showed 512B granularity and a 2G maximum on the LUKS device. After restart I found `discards` among its active flags and Btrfs mounted with `discard=async`. |
| Power profiles | Both tuned and tuned-ppd were active. The tmpfiles entry gave `/var/log/tuned` the label `tuned_log_t` and mode 0750. I found no tuned denials in the audit log. |
| Time zone | I found `America/New_York`, a synchronized clock and both location and `automatic-timezone` enabled. I could not identify the location provider. GeoClue’s own journal showed only starts and stops. |

## Firewall and discovery

The VM’s network interface was in the default `public` zone. My first SSH connection from the Mac failed. I had started sshd on December 4, but it did not start again when I rebooted. I enabled it by hand on December 5 at 07:37, as the service link’s timestamp confirmed. I also added `ssh` to the running firewall configuration for the test. It was the only service allowed in `public` when the script ran. A new installation left sshd disabled and the zone closed.

The `work` zone contained `tailscale0` and allowed `dhcpv6-client mdns ssh`. The `tcbl-cockpit` policy was active for home and work.

Only Avahi listened on port 5353. With no host name set, it announced `linux.local`. The systemd-resolved service had mDNS disabled and listened on 5355 for LLMNR.

## Labels, boot options and services

SELinux was enforcing. At the first check I counted 14 denials. Ten involved permissive domains, including `sys_rawio` for bootctl and systemd-pcrlock, and findmnt in the snapper plugin’s domain. The four enforced denials prevented hwclock from writing in `/etc`. The audit records did not identify its caller.

The files I found under `/var/cache/zypp/raw` and the Plymouth debug log had the label `unlabeled_t`. Their parent directories were labeled. My first listing stopped after 15 lines. I repeated the check to get a count.

The kernel command line contained two copies of `quiet`, `security=selinux` and a splash option. I also saw the bootctl random-seed warning, errors collecting CXL traces in rasdaemon and spice-vdagent messages from the emulated machine.

At login I saw three instances of “Failed to start Application launched by gnome-session-service”. A polkit request for root ended with “Process 1912 terminated”. I wanted to know which applications had failed and how polkit handled a locked root account.

## Follow-up checks

I used [`vm2-check2.sh`](vm2-check2.sh) to identify the processes and review the [complete output](../Raw%20Data/Agama%20VM/vm2-check2.txt).

**Authorization.** The openSUSE rule offered root and, for a member of an administrator group, the user. The base pattern required `sudo-policy-wheel-auth-self`, which supplied `51-wheel.rules`. The first user belonged to wheel. Process 1912 was the greeter’s gnome-shell requesting `org.debian.pcsc-lite.access_pcsc` as its session ended, the same sequence I had seen on silversurfer. I did not exercise an administrator prompt in the user’s session.

**Login.** The three entries belonged to gnome-keyring autostart (pkcs11, secrets and ssh). Each process exited before systemd could attach it to the scope, producing “No PIDs left to attach to the scope's control group”. The `polkit-gnome` agent also started and failed to register because gnome-shell was already the agent. I want to review the dependency on `polkit-gnome` in the pattern. I had followed openSUSE’s GNOME pattern.

**Hardware clock.** By the second check I counted five denials, two at boot and three during running sessions at 21:23, 07:32 and 08:06. I found no unit, udev rule or NetworkManager script naming hwclock. The base pattern required `qemu-guest-agent` and I found it running. I suspected the emulator had asked the agent to set the clock and hwclock had tried to create `/etc/adjtime`, which did not exist. I could not confirm the sequence. I found no corresponding denials on silversurfer.

**Console greeting.** I traced the text to `/usr/lib/issue.d/10-openSUSE.issue` in Benchtop’s `openSUSE-release`. The spec generated it from the openSUSE product name and codename. My patch had changed only os-release. On December 5 I extended `_obs-meta/000release-packages/tcbl-os-release.diff` to cover the greeting in `issue.d` and `issue.net`. I checked the patch against that day’s Factory spec and submitted revision 3 to OBS. I had yet to verify the build.

**Labels.** Of 28 differences, 25 were repository data under `/var/cache/zypp`, one was `/var/log/plymouth-debug.log` and two were deliberate customizations. I found no denial naming `unlabeled_t`. I did not establish whether the same files would be unlabeled in another distribution installed with Agama.
