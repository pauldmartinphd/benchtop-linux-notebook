# Network services

Configuration notes and sharing features to evaluate. The service-opening commands below describe the home-zone setup, not a requirement to expose every service on every network.

## Avahi (mDNS / Bonjour)

    sudo systemctl enable --now avahi-daemon

## Hostname Resolution
##### /etc/nsswitch.conf.d/10-hostname.conf
Change line `hosts: files mdns_minimal [NOTFOUND=return] dns` to:

	hosts:      files myhostname mdns_minimal [NOTFOUND=return] dns

## Firewall Configuration

    firewall-cmd --get-active-zones
    firewall-cmd --permanent --zone=home --change-interface=<interface>
    sudo firewall-cmd --reload

    sudo firewall-cmd --permanent --zone=home --add-service=ssh
    sudo firewall-cmd --permanent --zone=home --add-service=mdns
    sudo firewall-cmd --permanent --zone=home --add-service=cockpit

#TODO — A TCBL machine does not answer to its `.local` name (silversurfer, December 3, 2026): `silversurfer.local` does not resolve from another machine on the same network, although avahi-daemon runs and announces that name. Two findings: the firewall's default zone, public, which the Wi-Fi connection is in, allows cockpit, dhcpv6-client and ssh, and not mdns; and both Avahi and systemd-resolved answer mDNS on the link, which Avahi warns about at start ("Detected another IPv4 mDNS stack running on this host. This makes mDNS unreliable"). Decided December 4, 2026 (Paul): Avahi is the only responder, and systemd-resolved's mDNS is off (`MulticastDNS=no` in `/usr/lib/systemd/resolved.conf.d/90-tcbl-mdns.conf`, benchtop-settings `85cd48f`), as Fedora builds systemd (`-Ddefault-mdns=no`). systemd-resolved was considered as the one responder and cannot be it: the programs that find printers, scanners and shares (CUPS, GNOME, PipeWire, SANE) use Avahi's interface, which systemd-resolved does not have; checked on the VM installation of December 4: Avahi's libraries are required by cups, cups-client, libcups2, ipp-usb, sane-backends, sane-airscan, gvfs-backends, pipewire-modules, pipewire-pulseaudio, samba-client-libs, geoclue2 and tinysparql. Programs still resolve `.local` names through nss-mdns (`mdns_minimal` in `/etc/nsswitch.conf`, seen on silversurfer). Not yet confirmed on TCBL. Open, with the firewall: firewalld's work zone has no `mdns`, so on a network marked work the name is not answered, and replies to Avahi's own multicast queries probably do not come in either (not tested), which would hide the printers of an office network; Decided December 4 (Paul): TCBL's `work.xml` gets `mdns`, as firewalld's home zone has it (tc-benchtop-settings `923bdb5`); the Tailscale interface is in that zone, so mDNS is accepted there too. Not yet tested.

#TODO — Firewall by kind of network. Decided (Paul, December 3, 2026): Cockpit and ssh are reachable only on networks that are not public, and the user has to be able to say what kind of network a connection is. Found so far:

- Cockpit is in the public zone because openSUSE's `cockpit-firewalld`, which the admin pattern requires, adds it to the default zone in its scriptlet. ssh is in firewalld's own public zone.
- firewalld's own zones already express the kinds: public allows ssh and dhcpv6-client; home and internal add mdns and samba-client; work allows ssh and dhcpv6-client. On a connection marked home, the `.local` name above would be answered.
- NetworkManager keeps the zone per connection (`connection.zone`) and firewalld applies it. GNOME Settings 51.1 has no control for it; nm-connection-editor has one (General, "Firewall zone"), as do Cockpit and nmcli.
- firewalld has no drop-in files for zones: a zone is changed by a whole file in `/etc/firewalld/zones` or by `firewall-cmd`, as `cockpit-firewalld` does. Policies are separate files (`/usr/lib/firewalld/policies`).
- Decided (Paul, December 3): TCBL redefines `public` itself, with nothing open; home and work are the kinds with open ports; internal is not one of TCBL's kinds. Not Fedora's way (a zone of its own made the default), which would leave firewalld's `public` with ssh.
- In tc-benchtop-settings since December 4 (`f517efc`): `/etc/firewalld/zones/public.xml` (firewalld's documented override of a zone) with no services, and a policy, `/usr/lib/firewalld/policies/tcbl-cockpit.xml`, that allows Cockpit from home and work to the host; ssh is in firewalld's own home and work; `cockpit-firewalld` leaves the admin pattern.
- Tried with firewalld 2.1.1 and three network namespaces, not on TCBL: from the public network ssh, Cockpit and another port are rejected; from home and from work ssh and Cockpit connect and the other port is rejected; ping is answered from all three.
- Decided further (Paul, December 3 and 4): `public` does not answer ping (`<icmp-block name="echo-request"/>`), and Tailscale's interface is in `work`, as a VPN, in place of a zone of its own. An interface is bound through its zone's file, so TCBL also ships `/etc/firewalld/zones/work.xml`: firewalld's work zone with `<interface name="tailscale0"/>` added. What is opened for work networks is then open over Tailscale too.
- Trials (firewalld 2.1.1, namespaces, IPv4 only): from public, ping and every port are rejected, while the machine's own outgoing ping and connections work; an interface named tailscale0 lands in work by itself, and from it, as from another work interface, ssh and Cockpit connect and another port is rejected.
- Decided (Paul, December 4): `public` has no `dhcpv6-client` either (UDP 546 to the link-local address). On a public network that assigns addresses only by DHCPv6 the machine gets no IPv6 address; automatic configuration and IPv4 are not affected. Android was the yardstick: until September 2025 it supported only automatic configuration, and since then it also uses DHCPv6, for prefix delegation, not for a single address as far as its announcement says. home and work keep the entry.
- Open: IPv6 is not tried; an installed system that already has its own `public.xml` (silversurfer) keeps it; firewalld's other zones, internal among them, stay in its list.

#TODO — A choice of the kind of network when a network is joined (Paul, December 4, 2026). When the machine connects to a network for the first time, NetworkManager or GNOME has to ask what kind it is, public, home or work, and store the answer as the connection's firewall zone (`connection.zone`). GNOME Settings 51.1 has no control for the zone at all; nm-connection-editor has one, but only afterwards and out of sight. Until this exists every new network is public: nothing on the machine is reachable, and on a network that assigns IPv6 addresses only by DHCPv6 the machine gets none until the connection is marked work or home, with nothing to say why. To work out: where the question belongs (GNOME Shell's network dialogs, GNOME Settings, an extension), and whether upstream GNOME has or wants it.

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
