# Thunderbolt dock on silversurfer

[Notebook](../README.md) · [My Linux notes](README.md) · [Build log](../Build%20Log/README.md)

**HP ZBook Ultra G1a, Ryzen AI Max+ 395**

I have seen two different problems with this dock. Occasionally the devices behind it did not appear when I connected it. On another occasion the dock disappeared while the laptop was suspended. I need to check which occurred before trying the rescan again.

## Devices missing after connection

The PCIe tunnel came up, but the hotplug driver missed devices behind it. I recorded this command to rescan the PCI buses manually.

```sh
echo 1 | sudo tee /sys/bus/pci/rescan
```

I also had an immediate rescan on a `change` event in `/etc/udev/rules.d/98-thunderbolt-rescan.rules`. I added that rule on November 8. The [packaged rule](../System%20Design/System%20Core/Drivers%20and%20Firmware.md#thunderbolt-dock-enumeration) uses a different name and waits half a second after authorization.

On [November 15](../Build%20Log/2026-11-15.md) I found `thunderbolt.ko` in the November 10 initrd. `pci-rescan.service` ran at 17:42:13 during boot and at 17:53:06 when I connected the dock. The devices appeared and I found no SELinux denials. My earlier rule was still on disk and in the initrd, so I could not tell which rule had caused the devices to appear.

## What I still need to check

On [November 28](../Build%20Log/2026-11-28.md) I found `/etc/udev/rules.d` empty. I still need to check the initrd for the old rule and reconnect the dock with only the packaged rule present. Compare the authorization time, the start of `pci-rescan.service` and the appearance of the devices before triggering a manual rescan.

I have yet to test the dock’s keyboard and display at the disk prompt. On the November 15 boot the TPM unlocked the disk without prompting me.

## Logout with the lid closed

I [recorded the freeze](../Build%20Log/2026-11-17.md) on November 17 and [read the journal](../Build%20Log/2026-11-19.md) on November 19. The boot in question was November 16. All times are Eastern.

| Time | Observation |
|---|---|
| 19:20:03 | I logged out with the lid closed. |
| 19:20:04 | logind suspended the laptop before GDM had started the next session. |
| During suspend | The journal recorded `thunderbolt 0000:c5:00.5: 0:2: lost during suspend, disconnecting`. The USB controller and the atlantic Ethernet adapter failed to resume with errors −19 and −110. |
| 19:20:10 | The laptop woke. GDM started and the rescan ran after the dock had already disconnected. |
| 19:20:20 | The external displays disappeared. |
| 19:20:35–40 | logind suspended again. The last entry was `PM: suspend entry (s2idle)`. |

When I opened the lid I could see the login screen. Neither the keyboard nor the touchpad worked. I held the power button to shut the machine down. I found no pstore record.

The journal puts the rescan after the first disconnect. It does not tell me why the dock disappeared or whether the second hang occurred entering or leaving suspend. I recorded the [implication for lid handling](../System%20Design/System%20Core/Power%20Management.md#closing-the-lid-while-docked) separately.
