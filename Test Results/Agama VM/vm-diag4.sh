#!/bin/bash
# Fourth set of checks on the TCBL test VM. Reads only; changes nothing.
# Run as root:  sudo bash vm-diag4.sh
exec 2>&1
export SYSTEMD_COLORS=0 NO_COLOR=1 SYSTEMD_PAGER=cat
sec() { echo; echo "===== $* ====="; }

sec "the label of /var/log/tuned"
ls -ldZ /var/log/tuned
matchpathcon /var/log/tuned /var/log/tuned/tuned-ppd.log
restorecon -nv /var/log/tuned
rpm -qf /var/log/tuned
rpm -ql tuned tuned-ppd | grep -E 'log|tmpfiles'
for f in $(rpm -ql tuned tuned-ppd | grep tmpfiles); do echo "--- $f"; cat "$f"; done
rpm -q selinux-policy selinux-policy-targeted
sesearch -T -s tuned_t -t var_log_t 2>&1 | head -5
sesearch -A -s tuned_ppd_t -t tuned_log_t 2>&1 | head -5

sec "hwclock and /etc/adjtime"
ls -lZ /etc/adjtime
grep 'avc:  denied' /var/log/audit/audit.log | grep hwclock | tail -1 | cut -c1-300
systemctl list-units --no-pager --all | grep -i -E 'hwclock|chrony' | cut -c1-120

sec "how the installer formatted the disk"
tar -xzOf /var/log/agama-installation/logs.tar.gz 2>/dev/null | grep -a -E 'luksFormat|pbkd' | sed -E 's/(pass(word|phrase)|key-file)[^ ,]*/\1…/gi' | cut -c1-500 | head -15
tar -tzf /var/log/agama-installation/logs.tar.gz | head -40

sec "the first boot's prediction messages"
journalctl -b -1 -q --no-pager | grep -i -E 'PCR 15|measure-pcr|Volume key' | cut -c1-200 | head -8
journalctl --list-boots --no-pager | tail -5
