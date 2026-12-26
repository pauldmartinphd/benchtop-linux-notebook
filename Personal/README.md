# My Linux notes

I keep the commands, settings and observations I may need the next time I configure a machine or run into the same problem. I link to the relevant Benchtop subsystem when the work also affects the distribution.

## Hardware and troubleshooting

| Setup or repair | Last result or next step | Related work in Benchtop |
|---|---|---|
| [Razer mouse sensitivity](Razer%20mouse.md) | I changed the sensitivity. I still need to record the procedure and check whether the setting persists. | [Razer support in libratbag](../System%20Design/UX%20and%20Desktop/Input%20Devices.md#razer-mice) |
| [Missing devices on my Thunderbolt dock](Thunderbolt%20dock.md) | The devices appeared with two rescan rules installed. Repeat the hotplug test with the packaged rule alone. | [PCI rescan service and initrd](../System%20Design/System%20Core/Drivers%20and%20Firmware.md#thunderbolt-dock-enumeration) |
| [Logout with the lid closed](Thunderbolt%20dock.md#logout-with-the-lid-closed) | The dock disconnected during suspend. The journal ends at a second suspend. | [Lid handling while docked](../System%20Design/System%20Core/Power%20Management.md#closing-the-lid-while-docked) |
| [Missing login screen on silversurfer](Workstation.md#missing-login-screen) | I removed the test environment files from the rescue shell. | [GDM and environment variables](../System%20Design/System%20Core/Boot%20and%20Init.md#the-december-3-recovery) |
| [Disk prompt and lid position](Workstation.md#power-and-disk-unlock) | The TPM unlocked the disk. I still need to try the password prompt with the lid closed. | [Disk unlock](../System%20Design/Security/Disk%20unlock.md) |
| [Failed fingerprint unlock](Workstation.md#screen-unlock) | Three failed fingerprint reads preceded a crash in the GDM session worker. | [Session loss after resume](../System%20Design/UX%20and%20Desktop/GNOME%20Configuration.md#session-loss-after-resume) |
| [Local name resolution](Workstation.md#local-name-resolution) | I could connect by address. The laptop had its own firewall settings. | [Firewall configuration](../System%20Design/Networking/Network%20Services.md#firewall-configuration) |

## Applications and ideas

* [Applications to try](Applications%20to%20try.md) — Document management, map editing, calendars and terminal tools
* [My workstation settings](Workstation.md#desktop-settings) — Browser, audio, fonts, themes and process priorities
* [My Flatpaks and extensions](Flatpaks.md) — What I installed on Galactus in August 2025
* [Ideas for later](Ideas.md) — Input devices, keyboard shortcuts and organizing files

[Benchtop design](../System%20Design/README.md) · [Build log](../Build%20Log/README.md)
