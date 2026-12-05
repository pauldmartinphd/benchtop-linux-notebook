#!/bin/bash
# Third set of checks on the TCBL test VM. Reads only; changes nothing.
# Run as root:  sudo bash vm-diag3.sh
exec 2>&1
export SYSTEMD_COLORS=0 NO_COLOR=1 SYSTEMD_PAGER=cat
sec() { echo; echo "===== $* ====="; }

sec "discard after the crypttab change and the restart"
lsblk -D
findmnt -no OPTIONS /
for m in $(lsblk -rno NAME,TYPE | awk '$2=="crypt"{print $1}'); do cryptsetup status "$m" | grep -E 'flags|device'; done
journalctl -b -q --no-pager | grep -i -E 'tpm2 token|measure-pcr|PCR 15|passphrase' | cut -c1-240 | head -15
sdbootutil status | sed -n '/^TPM2 policy/,/^Recovery/p'

sec "why tuned-ppd cannot write its log"
systemctl cat tuned-ppd.service
ls -ldZ /var/log/tuned /var/log/tuned/*
ps -eZ | grep -i tuned
systemctl is-active auditd
grep -c 'avc:  denied' /var/log/audit/audit.log
grep 'avc:  denied' /var/log/audit/audit.log | sed -E 's/.*avc:  denied//; s/pid=[0-9]+ //; s/ino=[0-9]+ //' | sort | uniq -c | sort -rn | head -25

sec "how the installer formatted the disk"
ls -la /var/log/agama-installation
zgrep -rhs -E 'luksFormat|pbkdf' /var/log/agama-installation | sed -E 's/(pass(word|phrase)|key-file)[^ ,]*/\1…/gi' | cut -c1-400 | head -12

sec "location and time zone"
rpm -q geoclue2 gnome-initial-setup
grep -rhsv '^#' /etc/geoclue /usr/etc/geoclue /usr/share/geoclue-2.0 | grep -i -E 'url|enable|\[' | head -30
sudo -u tester gsettings get org.gnome.desktop.datetime automatic-timezone
sudo -u tester gsettings get org.gnome.system.location enabled
