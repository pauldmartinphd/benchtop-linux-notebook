#!/bin/bash
# Checks on the second TCBL test installation (installer Build16.1). Reads only.
# Run as root:  sudo bash vm2-check.sh
exec 2>&1
export SYSTEMD_COLORS=0 NO_COLOR=1 SYSTEMD_PAGER=cat
U=${SUDO_USER:-tester}
sec() { echo; echo "===== $* ====="; }

sec "system"
date; grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release; uname -r
rpm -q tc-benchtop-settings tc-benchtop-branding distribution-logos-tc-benchtop patterns-tc-benchtop-base agama-products-tcbl sdbootutil
systemctl is-system-running
systemctl --failed --no-pager
cat /proc/cmdline

sec "discard"
lsblk -D
cat /etc/crypttab
findmnt -no OPTIONS /
for m in $(lsblk -rno NAME,TYPE | awk '$2=="crypt"{print $1}'); do cryptsetup status "$m" | grep -E 'flags|device'; done
tar -xzOf /var/log/agama-installation/logs.tar.gz 2>/dev/null | grep -a -i -E 'tcbl-crypttab-discard|postPartitioning|post_partitioning' | cut -c1-220 | head -8

sec "TPM"
sdbootutil status | sed -n '/^Devices/,/^Last update/p'
journalctl -b -q --no-pager | grep -i -E 'TPM2 token|Volume key|measure-pcr-prediction|PCRs .* dropped' | cut -c1-200 | head -8
dev=$(lsblk -rno PATH,FSTYPE | awk '$2=="crypto_LUKS"{print $1; exit}')
cryptsetup luksDump "$dev" | sed -n '/^Keyslots:/,/^Tokens:/p' | grep -E '^  [0-9]+:|PBKDF'
efibootmgr | head -4

sec "time zone and location"
timedatectl | head -5
sudo -u "$U" gsettings get org.gnome.desktop.datetime automatic-timezone
sudo -u "$U" gsettings get org.gnome.system.location enabled
sudo -u "$U" gsettings get org.gnome.desktop.background picture-uri
sudo -u "$U" gsettings get org.gnome.desktop.background picture-uri-dark
journalctl -b -q --no-pager | grep -i -E 'geoclue|timezone' | tail -8 | cut -c1-220

sec "tuned"
ls -ldZ /var/log/tuned
systemctl is-active tuned tuned-ppd
cat /usr/lib/tmpfiles.d/90-tcbl-tuned-log.conf | tail -1

sec "firewall"
firewall-cmd --get-default-zone
firewall-cmd --get-active-zones
firewall-cmd --list-all
firewall-cmd --info-zone=work
firewall-cmd --info-policy=tcbl-cockpit
ls -l /etc/firewalld/zones
systemctl is-enabled sshd

sec "mDNS"
resolvectl mdns
ss -ulnp | grep -E ':5353|:5355'
journalctl -b -q --no-pager -u avahi-daemon | grep -i -E 'another|Host name' | cut -c1-200

sec "THP shrinker"
cat /sys/kernel/mm/transparent_hugepage/khugepaged/max_ptes_none
journalctl -k -b -q --no-pager | grep -i khugepaged

sec "SELinux denials (audit log)"
getenforce
grep -c 'avc:  denied' /var/log/audit/audit.log
grep 'avc:  denied' /var/log/audit/audit.log | sed -E 's/.*avc:  denied//; s/pid=[0-9]+ //; s/ino=[0-9]+ //' | sort | uniq -c | sort -rn | head -15
echo "--- hwclock: the records of its last denial"
id=$(grep 'comm="hwclock"' /var/log/audit/audit.log | tail -1 | sed -E 's/.*audit\(([0-9.]+:[0-9]+)\).*/\1/')
[ -n "$id" ] && grep -F "$id" /var/log/audit/audit.log | cut -c1-500
echo "--- labels that differ from the policy"
restorecon -Rnv / 2>/dev/null | grep -v -E ' /(run|dev|proc|sys)/' | head -15

sec "errors of this boot"
journalctl -b -q -p err --no-pager | cut -c1-220 | head -30
