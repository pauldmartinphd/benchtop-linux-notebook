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

#TODO — A TCBL machine does not answer to its `.local` name (silversurfer, December 3, 2026): `silversurfer.local` does not resolve from another machine on the same network, although avahi-daemon runs and announces that name. Two findings: the firewall's default zone, public, which the Wi-Fi connection is in, allows cockpit, dhcpv6-client and ssh, and not mdns; and both Avahi and systemd-resolved answer mDNS on the link, which Avahi warns about at start ("Detected another IPv4 mDNS stack running on this host. This makes mDNS unreliable"). To decide: which of the two answers.

#TODO — Firewall by kind of network. Decided (Paul, December 3, 2026): Cockpit and ssh are reachable only on networks that are not public, and the user has to be able to say what kind of network a connection is. Found so far:

- Cockpit is in the public zone because openSUSE's `cockpit-firewalld`, which the admin pattern requires, adds it to the default zone in its scriptlet. ssh is in firewalld's own public zone.
- firewalld's own zones already express the kinds: public allows ssh and dhcpv6-client; home and internal add mdns and samba-client; work allows ssh and dhcpv6-client. On a connection marked home, the `.local` name above would be answered.
- NetworkManager keeps the zone per connection (`connection.zone`) and firewalld applies it. GNOME Settings 51.1 has no control for it; nm-connection-editor has one (General, "Firewall zone"), as do Cockpit and nmcli.
- firewalld has no drop-in files for zones: a zone is changed by a whole file in `/etc/firewalld/zones` or by `firewall-cmd`, as `cockpit-firewalld` does. Policies are separate files (`/usr/lib/firewalld/policies`).
- To work out: how the public zone loses ssh and Cockpit and the other zones gain Cockpit in a supported way (Fedora Workstation ships a zone of its own as a precedent), and where the user chooses the kind of network.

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
