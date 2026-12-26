# Networking

[Notebook](../../README.md) · [System design](../README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

On December 3 I could reach silversurfer by address but could not resolve its local name. That distinction mattered when I looked at printer discovery. A working connection to a known address tells me little about whether another machine can discover a service.

| Subject | Scope |
|---|---|
| [Network services](Network%20Services.md) | NetworkManager, firewalld, mDNS, file sharing and remote administration |
| [Printing and scanning](Printing.md) | Driverless printing over IPP, IPP over USB and scanner discovery |
| [Self-hosted services](Self-Hosted%20Services.md) | Protocols, server software and clients under consideration |
| [Network performance](../Performance/Network%20Tuning.md) | Congestion control, queuing and DNS configuration |
| [Tailscale](../System%20Core/Pre-Packaged%20Environment.md#tailscale-and-desktop-integration) | Interface management and desktop integration |

## What I verified

I first tested the zone rules with network namespaces. On the [second Agama installation](../../Test%20Results/Agama%20VM/Build16.1.md#firewall-and-discovery) I checked that the default zone was `public`, that the `work` zone included mDNS and that Avahi was the only mDNS responder. An end-to-end test of printer discovery on an office network is a separate experiment.
