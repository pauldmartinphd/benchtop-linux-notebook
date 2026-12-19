# Build Log

One file per day of work on Technicomp Benchtop Linux, named by date.

Days through October 6 are reconstructed from the commit histories of the build repositories and this notebook (including the notes as committed), OBS package revisions, and the design notes and audit kept in the notes vault's outputs folder. They record what changed and when, and the reasoning where those sources give it. From October 12 the entries also draw on the working-session record, so they include findings, decisions and reversals. Times are US Eastern.

Commit hashes refer to these repositories: [benchtop-settings](https://github.com/TechnicompLabs/benchtop-settings), [benchtop-patterns](https://github.com/TechnicompLabs/benchtop-patterns), [benchtop-image](https://github.com/TechnicompLabs/benchtop-image), [benchtop-branding](https://github.com/TechnicompLabs/benchtop-branding) and [benchtop-linux-notebook](https://github.com/pauldmartinphd/benchtop-linux-notebook). OBS packages without a git repository (OpenRGB, nmap, health-checker) are cited by revision.

## Before September 3

There is no daily record before the notes were imported. This background comes from a design summary in an October 25 export of earlier notes (last updated September 15), and from the status note in the NixOS-Based Distro Build Plan. It is a summary, not a log, and parts of it were superseded later.

- The project: a Linux distribution under Technicomp Labs, intended for public distribution, with an immutable core from a minimal, well-tested base.
- Bases evaluated: NixOS Unstable against openSUSE Aeon/MicroOS, judged on the quality of upstream integration testing and the likelihood of package breakage. A concern about MicroOS snapshots (created but not marked bootable after extended inactivity) was recorded as resolved.
- August 15 decision: "Aeon now, NixOS later". v1 ships as an Aeon derivative, and the NixOS plan becomes the long-term target. The base later became Slowroll (September 4) and then Tumbleweed (September 7), and the reasons for rejecting NixOS were committed on October 21.
- Kernel: an LTS kernel adopted 3 to 6 months after its LTS designation and updated about once a year.
- GNOME: n−1 (old stable), updated twice a year.
- Applications: Flatpak and AppImage for GUI applications. Nix for user packages outside the immutable core was later replaced by Homebrew.
- Storage: Btrfs, with home on a separate subvolume for snapshots.

## Days

| Date | Work |
|---|---|
| [2026-09-03](2026-09-03.md) | Design notes imported |
| [2026-09-04](2026-09-04.md) | Settings package started; OBS push-to-build |
| [2026-09-07](2026-09-07.md) | Tumbleweed as the base |
| [2026-09-14](2026-09-14.md) | Pattern and image started |
| [2026-09-16](2026-09-16.md) | Settings corrected; install-time encryption |
| [2026-09-18](2026-09-18.md) | THP, Brave policy and tik-config fixes |
| [2026-09-19](2026-09-19.md) | GDM added |
| [2026-09-21](2026-09-21.md) | Webhooks fixed; tik runs |
| [2026-09-22](2026-09-22.md) | Installer modules and branding |
| [2026-09-23](2026-09-23.md) | Live login flow; systemd-resolved; upstream defaults removed |
| [2026-09-24](2026-09-24.md) | Repository, update policy, OpenRGB, branding |
| [2026-09-25](2026-09-25.md) | Manual pages and toolchain |
| [2026-09-26](2026-09-26.md) | Notes reorganized; languages in the pattern |
| [2026-09-27](2026-09-27.md) | Pattern in 28 categories; Flathub per user; nmap |
| [2026-09-29](2026-09-29.md) | Kernel command line moved into configuration files |
| [2026-10-03](2026-10-03.md) | Hibernation TODO |
| [2026-10-06](2026-10-06.md) | IOMMU; health-checker rollback without reboot |
| [2026-10-12](2026-10-12.md) | Pattern split; snapshot gate designed; raw_gadget found in the image |
| [2026-10-13](2026-10-13.md) | Connect idea; USB emulation and flashrom notes |
| [2026-10-19](2026-10-19.md) | kmscon considered |
| [2026-10-21](2026-10-21.md) | Snapshot gate reverted; Tumbleweed repositories added; notebook renamed |
| [2026-10-22](2026-10-22.md) | JACK documented |
| [2026-10-25](2026-10-25.md) | Hardware rules from other projects; Homebrew per user; rasdaemon; install test |
| [2026-10-26](2026-10-26.md) | Synchronous discard and SELinux labels on the installed system |
| [2026-10-27](2026-10-27.md) | Installer fixes: discard, progress, host name, live-session cleanup, SELinux relabel; GUI launchers of Racket and amdgpu_top hidden |
| [2026-10-28](2026-10-28.md) | Notebook licensed CC BY-SA 4.0; Agama as the eventual installer; Easy Anti-Cheat requirements; AI launcher and Emacs text keys noted |
| [2026-10-29](2026-10-29.md) | First-boot checks confirmed; Arch Wiki gaming tweaks considered |
| [2026-10-30](2026-10-30.md) | System configuration moved from config.sh into packages; tik's files packaged; /tmp limit; YaST pulled in by an update, conflict added |
| [2026-11-01](2026-11-01.md) | crun beside runc |
| [2026-11-02](2026-11-02.md) | Brain-and-globe mark; installer copies of upstream reduced and checked at build time; upstream reports drafted |
| [2026-11-03](2026-11-03.md) | Laptop restarted in suspend and waited at the disk prompt; TPM PCR 7; chrony clock 5 hours ahead |
| [2026-11-04](2026-11-04.md) | Power at the disk prompt |
| [2026-11-05](2026-11-05.md) | System76 Scheduler; themes and fonts; Kvantum follows the dark style; image unresolvable (malcontent); disk-prompt power-off; disk password; chrony |
| [2026-11-06](2026-11-06.md) | Image builds again; image description trimmed, no overlay; Firefox for every user; PCI rescan for Thunderbolt docks |
| [2026-11-07](2026-11-07.md) | The browser: Firefox ESR Flatpak with the Firefox GNOME theme; Collabora Office as the office suite |
| [2026-11-08](2026-11-08.md) | Hibernation under lockdown: the upstream route; nano; fingerprint for sudo and administrator prompts |
| [2026-11-13](2026-11-13.md) | Panic screen QR code: an idea for the TCBL kernel; Waydroid needs binder |
| [2026-11-14](2026-11-14.md) | Drop to Shell details; Tally to replace Quick Settings Tweaks |
| [2026-11-15](2026-11-15.md) | PackageKit arrived with an update; updates install only required packages |
| [2026-11-17](2026-11-17.md) | Sarasa Gothic added; a freeze after logging out on the dock |
| [2026-11-19](2026-11-19.md) | The dock dropped after a resume, then a hang in the next suspend; TCBL's user services run for the login screen's user |
| [2026-11-20](2026-11-20.md) | Tumbleweed moves to Agama by the end of 2026 |
| [2026-11-21](2026-11-21.md) | chrony's `-s` has no Bugzilla report; sdbootutil fix prepared |
| [2026-11-28](2026-11-28.md) | sdbootutil link removed; status of the other workarounds; online Agama installer; journal access for wheel; silversurfer: session lost at unlock, no login screen after a test |
| [2026-12-03](2026-12-03.md) | silversurfer repaired from the rescue shell; the rescue instruction corrected |
| [2026-12-04](2026-12-04.md) | firewall: Tailscale in work, public fully closed; TODOs: choosing the kind of network, a low-memory window, the outbound firewall in GNOME Settings; Avahi the only mDNS responder; first Agama installation in a VM and what its checks found; a GRUB theme for the installer medium; discard through LUKS; the time zone from the location; tuned-ppd (bsc#1293386); second installation, with Build16.1: Technicomp boot menu, discard and automatic time zone work |
| [2026-12-05](2026-12-05.md) | checks on the second VM installation: discard, tuned-ppd, time zone, firewall and mDNS confirmed; PBKDF2 in spite of the product file's key; the console greeting; tik and the self-installing image retired |
| [2026-12-08](2026-12-08.md) | maccurves considered and not taken; GNOME 51's custom acceleration profile as an idea |
| [2026-12-09](2026-12-09.md) | wanted features: OCR text selection in Gwenview; page arranging and signatures in Okular; applications that stop responding, as a requirement; Bluefin reviewed for what Benchtop could take up |
| [2026-12-12](2026-12-12.md) | cryptographic defaults: post-quantum first, no 256-bit curves, RSA 4096, as preferred defaults; the P-256 news of December; a check script |
| [2026-12-19](2026-12-19.md) | SSH at the login screen; the login screen to follow the user's settings, upstream; silversurfer does not suspend at the login screen on AC power |
