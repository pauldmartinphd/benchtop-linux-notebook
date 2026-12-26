# Security

[Notebook](../../README.md) · [System design](../README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I check the security settings at the point where they take effect. For example, I enabled SSH to collect the results of an installation test. The resulting service state would be misleading if I used it to describe a new installation. The [December 5 checks](../../Build%20Log/2026-12-05.md) include the time I enabled the service and the temporary firewall change.

## System policy

| Area | Design and observations |
|---|---|
| [System security](Security%20Architecture.md) | Software selection, kernel controls, application access and administrative privileges |
| [Disk unlock and recovery](Disk%20unlock.md) | Differences between tik and Agama, TPM enrollment and the effect of firmware changes |
| [Login and authentication](../UX%20and%20Desktop/GNOME%20Configuration.md#fingerprint-reader) | Password at first login, keyring access and fingerprint authentication after login |
| [Network exposure](../Networking/Network%20Services.md#firewall-configuration) | Connection zones, SSH, Cockpit and local service discovery |
| [Cryptographic policy](Security%20Architecture.md#cryptography-and-encryption) | The December review, observations on silversurfer and the defaults I decided to keep |
| [Hibernation](../Kernel/Hibernation.md) | Interaction between Secure Boot, kernel lockdown and a saved system image |

## Verification

I distinguish a policy I selected, an entry in a configuration file and the behavior I observed. On the second Agama installation I checked the active zone, listening processes and SELinux audit log. The [test results](../../Test%20Results/Agama%20VM/Build16.1.md) also record which checks I performed in a VM.

The [analysis tools](Security%20Tools.md) are applications I use or am considering for the workstation. Their inclusion in that list says nothing about the privileges of a new account.
