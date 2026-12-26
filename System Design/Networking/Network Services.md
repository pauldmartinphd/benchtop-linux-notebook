# Network services

[Notebook](../../README.md) · [Networking](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

On [December 3](../../Build%20Log/2026-12-03.md) I could connect to silversurfer by address after repairing the laptop, but the name did not resolve. I examined three parts of the configuration separately. The machine has to announce a name, the other machine has to resolve it and the firewall has to admit the traffic for the service I want to use.

## Avahi (mDNS / Bonjour)

On silversurfer, Avahi advertised `silversurfer.local`, but the wireless connection was in the public zone, which did not admit mDNS. Both Avahi and systemd-resolved were answering mDNS queries. Avahi reported "Detected another IPv4 mDNS stack running on this host. This makes mDNS unreliable". The warning alone did not identify the cause of the failed lookup.

I kept Avahi because CUPS, GNOME, PipeWire and SANE use its interface. In the VM I found dependencies on its libraries in cups, cups-client, libcups2, ipp-usb, sane-backends, sane-airscan, gvfs-backends, pipewire-modules, pipewire-pulseaudio, samba-client-libs, geoclue2 and tinysparql. systemd-resolved does not provide that interface.

On December 4 I set `MulticastDNS=no` in `/usr/lib/systemd/resolved.conf.d/90-tcbl-mdns.conf` (benchtop-settings `85cd48f`). Fedora made the corresponding choice at build time with `-Ddefault-mdns=no`. On [Build16.1](../../Test%20Results/Agama%20VM/Build16.1.md#firewall-and-discovery) I verified that only Avahi listened on port 5353. I still need to check discovery between machines on a work network.

    sudo systemctl enable --now avahi-daemon

## Hostname Resolution

On silversurfer I found `mdns_minimal` in `/etc/nsswitch.conf`. My earlier example for `/etc/nsswitch.conf.d/10-hostname.conf` added `myhostname` to `hosts: files mdns_minimal [NOTFOUND=return] dns`.

	hosts:      files myhostname mdns_minimal [NOTFOUND=return] dns

## Firewall Configuration

I had my own [firewall configuration on silversurfer](../../Personal/Workstation.md#local-name-resolution). I used a [fresh installation](../../Test%20Results/Agama%20VM/Build16.1.md#firewall-and-discovery) to check the distribution defaults.

NetworkManager records the choice in `connection.zone` for each connection. firewalld applies the corresponding rules. My initial installation inherited SSH in `public`, and the `cockpit-firewalld` scriptlet added Cockpit to the default zone. I removed that package from the admin pattern and changed the zone definitions.

| Zone | Intended behavior in the December configuration |
|---|---|
| `public` | Default for a new connection. No services opened. Reject incoming echo requests and omit `dhcpv6-client`. |
| `home` | Allow SSH, mDNS and Cockpit. Keep the DHCPv6 client entry. |
| `work` | Allow SSH and Cockpit. I added mDNS in `923bdb5` for office discovery and assigned `tailscale0` to this zone. Its policy therefore applies over Tailscale as well. |

An allowed service must also be running. On the [December 5 installation](../../Build%20Log/2026-12-05.md) I enabled sshd and opened SSH temporarily to collect the results. A new installation left sshd disabled.

### How I applied and checked the rules

- firewalld's own zones already express the kinds: public allows ssh and dhcpv6-client; home and internal add mdns and samba-client; work allows ssh and dhcpv6-client. On a connection marked home, the `.local` name above would be answered.
- NetworkManager keeps the zone per connection (`connection.zone`) and firewalld applies it. GNOME Settings 51.1 has no control for it; nm-connection-editor has one (General, "Firewall zone"), as do Cockpit and nmcli.
- firewalld has no drop-in files for zones: a zone is changed by a whole file in `/etc/firewalld/zones` or by `firewall-cmd`, as `cockpit-firewalld` does. Policies are separate files (`/usr/lib/firewalld/policies`).
- Decided (December 3): TCBL redefines `public` itself, with nothing open; home and work are the kinds with open ports; internal is not one of TCBL's kinds. Not Fedora's way (a zone of its own made the default), which would leave firewalld's `public` with ssh.
- In tc-benchtop-settings since December 4 (`f517efc`): `/etc/firewalld/zones/public.xml` (firewalld's documented override of a zone) with no services, and a policy, `/usr/lib/firewalld/policies/tcbl-cockpit.xml`, that allows Cockpit from home and work to the host; ssh is in firewalld's own home and work; `cockpit-firewalld` leaves the admin pattern.
- Tried with firewalld 2.1.1 and three network namespaces, not on TCBL: from the public network ssh, Cockpit and another port are rejected; from home and from work ssh and Cockpit connect and the other port is rejected; ping is answered from all three.
- Decided further (December 3 and 4): `public` does not answer ping (`<icmp-block name="echo-request"/>`), and Tailscale's interface is in `work`, as a VPN, in place of a zone of its own. An interface is bound through its zone's file, so TCBL also ships `/etc/firewalld/zones/work.xml`: firewalld's work zone with `<interface name="tailscale0"/>` added. What is opened for work networks is then open over Tailscale too.
- Trials (firewalld 2.1.1, namespaces, IPv4 only): from public, ping and every port are rejected, while the machine's own outgoing ping and connections work; an interface named tailscale0 lands in work by itself, and from it, as from another work interface, ssh and Cockpit connect and another port is rejected.
- Decided (December 4): `public` has no `dhcpv6-client` either (UDP 546 to the link-local address). On a public network that assigns addresses only by DHCPv6 the machine gets no IPv6 address; automatic configuration and IPv4 are not affected. Android was the yardstick: until September 2025 it supported only automatic configuration, and since then it also uses DHCPv6, for prefix delegation, not for a single address as far as its announcement says. home and work keep the entry.
- Open: IPv6 is not tried; an installed system that already has its own `public.xml` (silversurfer) keeps it; firewalld's other zones, internal among them, stay in its list.

### Selecting a network

I would like NetworkManager or GNOME to ask whether a new connection is public, home or work. GNOME Settings 51.1 lacked a selector. I could change the setting afterward through nm-connection-editor, Cockpit or nmcli. I still need to decide where to present that choice and whether GNOME has an upstream proposal.

On a network that assigns addresses only through DHCPv6, omitting `dhcpv6-client` in the default zone could leave a user without an IPv6 address. My namespace tests covered IPv4. I would test IPv6 and printer discovery independently.

### Earlier home-zone example

The following example assigns an interface to a home network and enables individual services in that zone.

    firewall-cmd --get-active-zones
    firewall-cmd --permanent --zone=home --change-interface=<interface>
    sudo firewall-cmd --reload

    sudo firewall-cmd --permanent --zone=home --add-service=ssh
    sudo firewall-cmd --permanent --zone=home --add-service=mdns
    sudo firewall-cmd --permanent --zone=home --add-service=cockpit

## File Sharing

* SMB3 File Sharing (considering whether to target lowest common denominator or highest)
* SSHFS/MOSHFS atomicity
* RustDesk screen sharing
* Bitwarden integration
* Web-based remote login (earlier idea; mechanism unspecified)
* Syncthing text file configuration
* Tailscale with headscale
* Nextcloud?
* Localsend (AirDrop equivalent)

## Remote Management

### Cockpit

    zypper in patterns-microos-cockpit cockpit-ws cockpit-tukit cockpit-machines
    systemctl enable --now cockpit.socket

## Mac OS X Network Sharing Services (Reference for Feature Parity)

### Content and Media

* File Sharing
* Media Sharing
* Screen Sharing
* Content Caching

### Accessories and Internet

* Bluetooth Sharing
* Printer Sharing
* Web Sharing

### Advanced

* Remote Management
* Remote Login
* Remote Application Scripting

### Other

* Target Disk Mode

### Additional historical references

* AirPlay Receiver, Xgrid Sharing, Web Sharing, DVD/CD Sharing

These were grouped as “deprecated” in the earlier notes. Their status varies by feature and platform version; the list is retained as a reference, not a current macOS support statement.
