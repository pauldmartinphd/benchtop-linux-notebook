# Hardware and system services

[Notebook](../../README.md) · [System design](../README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I keep the pieces of a hardware investigation together here. For example, when a display fails to return after resume, I need to determine whether the machine detected the dock, whether the driver initialized the device and whether the desktop session survived. Those observations come from different parts of the system.

| Component | Notes and evidence |
|---|---|
| [Workstation design](Distro%20Vision.md) | Release policy, hardware baseline and alternatives I considered |
| [Drivers and firmware](Drivers%20and%20Firmware.md) | Graphics, codecs, peripheral access, wireless configuration and hardware monitoring |
| [Power management](Power%20Management.md) | Power profiles, power consumption and the log directory correction tested in December |
| [Audio](Audio.md) | PipeWire, JACK applications, echo cancellation and scheduling |
| [Boot and login services](Boot%20and%20Init.md) | Service timeouts, graphical login, recovery and the interval before the desktop starts |
| [Filesystems](Filesystems.md) | Removable media, archive formats and earlier layout proposals |
| [User environment](Pre-Packaged%20Environment.md) | Per-user software sources, shell initialization, backup and desktop integration |

## Following a resume failure

I recorded a freeze after logout on [November 17](../../Build%20Log/2026-11-17.md). On [November 19](../../Build%20Log/2026-11-19.md) I reconstructed the sequence from the November 16 journal. My [dock notes](../../Personal/Thunderbolt%20dock.md) give the times and the remaining tests. I keep those observations separate from the [December 3 login failure](../../Build%20Log/2026-12-03.md), which I could correct by removing an environment file.

For the earlier stages of startup see the [bootloader](../Bootloader/README.md), [kernel](../Kernel/README.md) and [storage](../Storage/README.md) sections.
