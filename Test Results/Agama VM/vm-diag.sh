#!/bin/bash
# Checks on the TCBL test VM after the Agama installation. Reads only; changes nothing.
# Run as root:  sudo bash vm-diag.sh
exec 2>&1
sec() { echo; echo "===== $* ====="; }

sec "date, kernel, system"
date; uname -r
grep -E '^(NAME|PRETTY_NAME|VERSION_ID)=' /etc/os-release
rpm -qa | wc -l

sec "kernel command line"
cat /proc/cmdline
for f in /etc/kernel/cmdline /usr/lib/kernel/cmdline /etc/kernel/cmdline.d/* /usr/lib/kernel/cmdline.d/*; do
    [ -e "$f" ] && { echo "--- $f"; cat "$f"; }
done

sec "Secure Boot, boot loader, firmware boot order"
mokutil --sb-state
bootctl status --no-pager | sed -n 1,30p
efibootmgr | head -20

sec "disks"
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
lsblk -D

sec "encryption"
for d in $(lsblk -rno PATH,FSTYPE | awk '$2=="crypto_LUKS"{print $1}'); do
    echo "--- $d"
    systemd-cryptenroll "$d"
    cryptsetup luksDump "$d" | grep -E 'Version|PBKDF|tpm2-|pcr|Tokens|systemd'
done
for m in $(lsblk -rno NAME,TYPE | awk '$2=="crypt"{print $1}'); do
    echo "--- $m"; cryptsetup status "$m" | grep -E 'cipher|device|flags'
done
echo "--- /etc/crypttab"; cat /etc/crypttab
echo "--- unlock messages of this boot"
journalctl -b -q --no-pager | grep -i -E 'tpm2|unseal|systemd-cryptsetup' | head -30

sec "file systems"
echo "--- /etc/fstab"; cat /etc/fstab
findmnt -t btrfs,vfat -o TARGET,SOURCE,FSTYPE,OPTIONS
findmnt /etc; findmnt /boot; findmnt /boot/writable; ls -ld /boot/writable
btrfs subvolume list /
btrfs filesystem usage / | sed -n 1,12p

sec "snapper"
snapper list
grep -E '^(NUMBER_LIMIT|NUMBER_LIMIT_IMPORTANT|TIMELINE_CREATE)=' /etc/snapper/configs/root

sec "SELinux"
getenforce
sestatus | head -8
echo "denials in this boot: $(journalctl -b -q --no-pager | grep -c 'avc:  denied')"
journalctl -b -q --no-pager | grep 'avc:  denied' | sed -E 's/.*avc:  denied//; s/pid=[0-9]+ //; s/ino=[0-9]+ //' | sort | uniq -c | sort -rn | head -15
echo "--- files without a proper label (first 20)"
find / /etc /var /home /root /opt /srv /usr/local -xdev \( -context '*:unlabeled_t:*' -o -context '*:default_t:*' \) 2>/dev/null | head -20

sec "repositories"
zypper -n lr -d
for f in /etc/zypp/repos.d/*.repo; do echo "--- $f"; cat "$f"; done

sec "packages"
rpm -q tc-benchtop-settings tc-benchtop-settings-rpm patterns-tc-benchtop-base \
    tc-benchtop-branding distribution-logos-tc-benchtop kexec-tools htop \
    firewalld cockpit cockpit-firewalld avahi nss-mdns sdbootutil systemd \
    selinux-autorelabel grub2 grub2-branding-openSUSE rocm-llvm-static cmake-full
echo "--- htop launcher (expected: none)"
ls -l /usr/share/applications/htop.desktop
rpm --eval '%{?_netsharedpath}'
echo "--- what requires rocm-llvm-static and cmake-full"
rpm -q --whatrequires rocm-llvm-static cmake-full

sec "what uses Avahi"
rpm -q --whatrequires 'libavahi-client.so.3()(64bit)' 'libavahi-common.so.3()(64bit)' 'libavahi-glib.so.1()(64bit)' avahi | sort -u

sec "mDNS"
resolvectl mdns
journalctl -b -u avahi-daemon -q --no-pager | grep -i -E 'another|WARNING|Host name'
ss -ulnp | grep -E ':5353|:5355'
grep '^hosts' /etc/nsswitch.conf /usr/etc/nsswitch.conf

sec "firewall"
systemctl is-active firewalld
firewall-cmd --get-default-zone
firewall-cmd --get-active-zones
firewall-cmd --list-all
ls -l /etc/firewalld/zones /usr/lib/firewalld/policies

sec "services"
for u in sshd cockpit.socket avahi-daemon firewalld NetworkManager systemd-resolved; do
    printf '%s: %s / %s\n' "$u" "$(systemctl is-enabled "$u" 2>&1)" "$(systemctl is-active "$u" 2>&1)"
done
systemctl is-system-running
systemctl --failed --no-pager
systemctl status measure-pcr-validator.service --no-pager | head -6

sec "user, root, time zone, console"
id tester
passwd -S root
timedatectl | head -4
cat /etc/vconsole.conf
hostnamectl --static
ls -la /etc/environment.d

sec "start-up time and errors of this boot"
systemd-analyze
journalctl -b -q -p err --no-pager | head -40
