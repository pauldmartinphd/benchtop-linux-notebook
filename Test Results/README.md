# Test results

[Notebook](../README.md) · [System design](../System%20Design/README.md) · [Raw data](Raw%20Data/README.md) · [Build log](../Build%20Log/README.md)

## Installation tests

I installed Benchtop twice in the same virtual machine on December 4, 2026. Both installations completed. The [Agama VM record](Agama%20VM/README.md) pairs each script with its output. I used the first installation to try changes by hand and the second to verify the revised [installer](../System%20Design/Installation/README.md).

| Installation | Result | Design notes |
|---|---|---|
| [Build15.8](Agama%20VM/Build15.8.md) | I enabled discard through LUKS and corrected the label on the tuned log directory after installation. | [Disk configuration](../System%20Design/Storage/README.md#discard-on-encrypted-storage) and [power profiles](../System%20Design/System%20Core/Power%20Management.md) |
| [Build16.1](Agama%20VM/Build16.1.md) | Both changes took effect on a fresh installation. The TPM unlocked the disk on both boots. GNOME selected US Eastern time after login. | [Disk unlock](../System%20Design/Security/Disk%20unlock.md) and [installer configuration](../System%20Design/Installation/README.md) |
| [Build16.1 network check](Agama%20VM/Build16.1.md#firewall-and-discovery) | Avahi alone answered mDNS. I enabled sshd and opened SSH in the running firewall configuration to collect the results. | [Firewall zones](../System%20Design/Networking/Network%20Services.md#firewall-configuration) |

## Workstation observations

I installed silversurfer with tik. These observations refer to that installation and the local changes described in the linked records. I keep the setup and recovery steps in [my Linux notes](../Personal/README.md).

| Date in 2026 | Observation | Limits of the result |
|---|---|---|
| [November 15](../Build%20Log/2026-11-15.md) | [Switching applications](../Personal/Workstation.md#desktop-settings) exchanged nice values 0 and 6. | I did not measure input latency or frame times. |
| [November 15](../Build%20Log/2026-11-15.md) | The devices on my [Thunderbolt dock](../Personal/Thunderbolt%20dock.md#devices-missing-after-connection) appeared when I connected it. | Two rescan rules were present. I could not isolate the effect of the packaged rule. |
| [November 16](../Build%20Log/2026-11-19.md) | The [dock disconnected during suspend](../Personal/Thunderbolt%20dock.md#logout-with-the-lid-closed) before the rescan ran. | The journal I reviewed on November 19 ends at the second suspend. I could not determine where the machine hung. |
| [November 28](../Build%20Log/2026-11-28.md) | The [GDM session worker](../System%20Design/UX%20and%20Desktop/GNOME%20Configuration.md#session-loss-after-resume) received SIGTRAP after three failed fingerprint reads. | I could not confirm the suspected file descriptor exhaustion. |
| [December 3](../Build%20Log/2026-12-03.md) | After I [removed the environment override](../Personal/Workstation.md#missing-login-screen), GDM started again. | The proposed explanation involving pam_env still needs to be reproduced. |
