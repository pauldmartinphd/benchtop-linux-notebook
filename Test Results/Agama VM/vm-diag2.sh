#!/bin/bash
# Second set of checks on the TCBL test VM. Reads only; changes nothing.
# Run as root:  sudo bash vm-diag2.sh
exec 2>&1
export SYSTEMD_COLORS=0 NO_COLOR=1 SYSTEMD_PAGER=cat
sec() { echo; echo "===== $* ====="; }

sec "tuned and tuned-ppd"
rpm -q tuned tuned-ppd power-profiles-daemon
systemctl is-enabled tuned tuned-ppd
systemctl status tuned tuned-ppd --no-pager -l | head -40
journalctl -b -q --no-pager -u tuned -u tuned-ppd | head -60
tuned-adm active
cat /etc/tuned/ppd.conf
ls /sys/firmware/acpi/platform_profile* /sys/class/power_supply 2>&1
systemd-detect-virt

sec "LUKS key slots (key derivation)"
dev=$(lsblk -rno PATH,FSTYPE | awk '$2=="crypto_LUKS"{print $1; exit}')
cryptsetup luksDump "$dev" | sed -n '/^Keyslots:/,/^Tokens:/p' | grep -E '^  [0-9]+:|PBKDF|Time cost|Memory|Iterations|Priority'

sec "how the installer formatted the disk"
ls -d /var/log/agama* /var/log/YaST2 2>&1
grep -rhs -E 'cryptsetup[^|]*luksFormat' /var/log/agama* /var/log/YaST2 2>/dev/null | sed -E 's/(key-file|password)[^ ]*/\1=…/g' | cut -c1-400 | head -5
grep -rhs -i -E 'pbkd' /var/log/agama* 2>/dev/null | cut -c1-300 | head -10

sec "repository file from the package"
ls -l /etc/zypp/repos.d/
rpm -V tc-benchtop-settings

sec "discard, as installed"
lsblk -D
cat /etc/crypttab
for m in $(lsblk -rno NAME,TYPE | awk '$2=="crypt"{print $1}'); do cryptsetup status "$m"; done
sdbootutil status

sec "smart card and polkit at login"
journalctl -b -q --no-pager | grep -i -E 'pcsc|polkitd.*(FAILED|authenticat)|polkit-agent' | cut -c1-300 | head -20

sec "firmware boot order"
efibootmgr | head -8
